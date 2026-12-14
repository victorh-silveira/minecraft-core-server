"""Portoes de qualidade Python: lint, tipagem estrita, testes, seguranca e build."""

import ast
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from gates_common import APP_ROOT, REPO_ROOT, run_tool
from quality_checks import check_radon, check_runtime_licenses, current_time, run_mutmut_gate, verify_coverage_json


PYPROJECT = APP_ROOT / "pyproject.toml"
REQUIREMENTS = APP_ROOT / "requirements.txt"
SRC_ROOT = APP_ROOT / "src"
LINT_TARGETS = ["app/src", "app/tests", "app/scripts", "run.py"]
MYPY_TARGETS = ["src", "tests"]
BANDIT_TARGETS = ["app/src", "app/scripts"]
FORBIDDEN_IMPORTS = {
    "domain": {"application", "infrastructure", "presentation"},
    "application": {"infrastructure", "presentation"},
}


def _top_module(name: str) -> str:
    """Extrai o nome do modulo raiz a partir de um caminho de importacao."""
    return name.split(".", 1)[0]


def stage_import_boundaries() -> None:
    """Valida fronteiras hexagonais proibindo imports externos em domain e application."""
    print("\n>>> Executando: Regras de dependencia hexagonal")
    violations: list[str] = []
    for layer, banned in FORBIDDEN_IMPORTS.items():
        root = SRC_ROOT / layer
        if not root.is_dir():
            continue
        for path in root.rglob("*.py"):
            tree = ast.parse(path.read_text(encoding="utf-8"))
            for node in ast.walk(tree):
                modules: list[str] = []
                if isinstance(node, ast.Import):
                    modules.extend(alias.name for alias in node.names)
                elif isinstance(node, ast.ImportFrom) and node.module:
                    modules.append(node.module)
                for module in modules:
                    if _top_module(module) in banned:
                        relative = path.relative_to(REPO_ROOT)
                        violations.append(f"{relative}: importa {module}")
    if violations:
        print("\n[ERRO] Violacao de dependencia entre camadas:")
        for violation in violations:
            print(f"  - {violation}")
        sys.exit(1)
    print("[OK] domain e application nao importam camadas externas.")


def stage_structure(max_lines: int = 300) -> None:
    """Garante limite maximo de linhas por arquivo Python e fronteiras hexagonais."""
    print(f"\n>>> Executando: Verificacao estrutural (maximo {max_lines} linhas)")
    violations: list[str] = []
    for path in [*APP_ROOT.rglob("*.py"), REPO_ROOT / "run.py"]:
        if ".venv" in path.parts or "venv" in path.parts or "mutants" in path.parts:
            continue
        if not path.is_file():
            continue
        with path.open("r", encoding="utf-8") as handle:
            count = len(handle.readlines())
            if count > max_lines:
                try:
                    display = path.relative_to(REPO_ROOT)
                except ValueError:
                    display = path
                violations.append(f"{display}: {count} linhas")
    if violations:
        print("\n[ERRO] Violacao de limite de linhas encontrada:")
        for violation in violations:
            print(f"  - {violation}")
        sys.exit(1)
    print(f"[OK] Todos os arquivos estao abaixo de {max_lines} linhas.")
    stage_import_boundaries()


def stage_lint() -> None:
    """Executa Ruff, Vulture, Pylint e verificacao estrutural em modo crash-first."""
    run_tool("ruff", ["check", *LINT_TARGETS], "Ruff Check", cwd=REPO_ROOT)
    run_tool("ruff", ["format", "--check", *LINT_TARGETS], "Ruff Format", cwd=REPO_ROOT)
    check_radon(SRC_ROOT)
    run_tool("vulture", [], "Vulture - codigo morto", cwd=APP_ROOT)
    run_tool(
        "pylint",
        [
            "--disable=all",
            "--enable=duplicate-code",
            "--min-similarity-lines=15",
            "app/src/",
            "app/scripts/operations/",
        ],
        "Pylint - deteccao de codigo duplicado",
        cwd=REPO_ROOT,
    )
    stage_structure()


def stage_validate() -> None:
    """Executa verificacao de tipagem estrita com mypy."""
    run_tool("mypy", ["--config-file", str(PYPROJECT), *MYPY_TARGETS], "mypy --strict", cwd=APP_ROOT)


def stage_test(fail_under: int = 100) -> None:
    """Executa interrogate 100%, pytest e relatorio de cobertura branch."""
    run_tool(
        "interrogate",
        ["-c", str(PYPROJECT), *LINT_TARGETS],
        "Interrogate - cobertura de docstrings (100%)",
        cwd=REPO_ROOT,
    )
    cov_json_path = APP_ROOT / "coverage.json"
    if cov_json_path.exists():
        cov_json_path.unlink()
    started_at = current_time()
    env = os.environ.copy()
    env["COVERAGE_FILE"] = str(Path(tempfile.gettempdir()) / "mcs-coverage")
    subprocess.run(
        [sys.executable, "-m", "coverage", "run", "--branch", "-m", "pytest"],
        check=True,
        text=True,
        cwd=APP_ROOT,
        env=env,
    )
    print(f"\n>>> Executando: Relatorio de cobertura (minimo {fail_under}%)")
    command = [sys.executable, "-m", "coverage", "report", f"--fail-under={fail_under}"]
    print(f"Comando: {' '.join(command)}")
    try:
        subprocess.run(command, check=True, text=True, cwd=str(APP_ROOT), env=env)
    except subprocess.CalledProcessError as error:
        print(f"Erro durante cobertura: {error}")
        sys.exit(error.returncode)
    subprocess.run(
        [sys.executable, "-m", "coverage", "json", "-o", str(cov_json_path)],
        check=True,
        text=True,
        cwd=APP_ROOT,
        env=env,
    )
    verify_coverage_json(cov_json_path, started_at, REPO_ROOT)
    run_mutmut_gate(APP_ROOT)


def stage_security() -> None:
    """Executa Bandit, Pip-audit e Gitleaks para auditoria de seguranca."""
    ignored_vulns = ["PYSEC-2022-42969"]
    ignore_args: list[str] = []
    for vuln in ignored_vulns:
        ignore_args.extend(["--ignore-vuln", vuln])
    run_tool("bandit", ["-r", *BANDIT_TARGETS, "-c", str(PYPROJECT)], "Bandit - analise de seguranca", cwd=REPO_ROOT)
    run_tool(
        "pip_audit",
        ["-r", str(REQUIREMENTS), *ignore_args],
        "Pip-audit - vulnerabilidades em dependencias",
        cwd=REPO_ROOT,
    )
    check_runtime_licenses()
    gitleaks = shutil.which("gitleaks")
    if gitleaks is None:
        raise FileNotFoundError("Gitleaks obrigatório no PATH")
    print(f"\n>>> Executando: Gitleaks\nComando: {gitleaks} detect --source . --verbose --redact")
    subprocess.run(
        [gitleaks, "detect", "--source", ".", "--verbose", "--redact", "--config", str(REPO_ROOT / ".gitleaks.toml")],
        check=True,
        text=True,
        cwd=REPO_ROOT,
    )


def stage_build() -> None:
    """Compila o bytecode Python para validacao sintatica do projeto."""
    targets = [str(SRC_ROOT), str(APP_ROOT / "scripts"), str(REPO_ROOT / "run.py")]
    print("\n>>> Executando: compileall (build Python)")
    subprocess.run(
        [sys.executable, "-m", "compileall", "-q", *targets],
        check=True,
        text=True,
        cwd=REPO_ROOT,
    )
    print("[OK] bytecode Python gerado.")
    run_tool("build", ["--wheel", "--no-isolation", "--outdir", "dist"], "Build Python Wheel", cwd=APP_ROOT)
