"""Testes de integridade da matriz de cobertura de agentes, regras e skills."""

import json
import os
import re
from pathlib import Path


def _get_repo_root() -> Path:
    """Retorna o diretorio raiz do repositorio a partir deste arquivo de teste."""
    return Path(__file__).resolve().parent.parent.parent.parent.parent


def _parse_matrix_rows(coverage_path: Path) -> list[tuple[str, str, str, str]]:
    """Extrai as linhas da tabela de cobertura em docs/agent-coverage.md."""
    content = coverage_path.read_text(encoding="utf-8")
    lines = content.splitlines()
    in_table = False
    rows: list[tuple[str, str, str, str]] = []
    for line in lines:
        if line.startswith("| Superficie |"):
            in_table = True
            continue
        if in_table:
            if line.startswith("|---"):
                continue
            if not line.startswith("|") or not line.strip():
                break
            parts = [part.strip() for part in line.split("|")[1:-1]]
            if len(parts) >= 4:
                rows.append((parts[0], parts[1], parts[2], parts[3]))
    return rows


def test_coverage_matrix_table_exists_and_parses() -> None:
    """Verifica existencia e quantidade minima de linhas da matriz de cobertura."""
    repo_root = _get_repo_root()
    coverage_path = repo_root / "docs" / "agent-coverage.md"
    assert coverage_path.is_file()
    rows = _parse_matrix_rows(coverage_path)
    assert len(rows) >= 10


def test_coverage_matrix_docs_exist() -> None:
    """Garante que todos os documentos referenciados na matriz existem em disco."""
    repo_root = _get_repo_root()
    coverage_path = repo_root / "docs" / "agent-coverage.md"
    rows = _parse_matrix_rows(coverage_path)
    docs_dir = repo_root / "docs"
    for _, doc_col, _, _ in rows:
        matches = re.findall(r"\[([^\]]+)\]\(([^)]+)\)", doc_col)
        for _, link in matches:
            target_path = (docs_dir / link).resolve()
            assert target_path.is_file(), f"Documento referenciado nao existe: {target_path}"


def test_coverage_matrix_rules_match_filesystem() -> None:
    """Garante paridade entre regras listadas na matriz e arquivos .mdc em .agents/rules."""
    repo_root = _get_repo_root()
    coverage_path = repo_root / "docs" / "agent-coverage.md"
    rows = _parse_matrix_rows(coverage_path)
    rules_dir = repo_root / ".agents" / "rules"
    assert rules_dir.is_dir()

    matrix_rules: set[str] = set()
    for _, _, rule_col, _ in rows:
        rules = re.findall(r"`([^`]+\.mdc)`", rule_col)
        for rule in rules:
            matrix_rules.add(rule)

    filesystem_rules = {path.name for path in rules_dir.glob("*.mdc")}
    assert matrix_rules == filesystem_rules


def _declared_global_skills(agents_path: Path) -> set[str]:
    """Extrai os nomes declarados na seção de skills globais do contrato."""
    _, heading, section = agents_path.read_text(encoding="utf-8").partition(
        "\n## Skills Globais e Economia de Tokens\n",
    )
    assert heading, "Seção de skills globais ausente em AGENTS.md"
    section = section.partition("\n## ")[0]
    bullets = (line for line in section.splitlines() if line.startswith("- "))
    return set(re.findall(r"`([a-z0-9]+(?:-[a-z0-9]+)*)`", "\n".join(bullets)))


def test_coverage_matrix_skills_declared_globally() -> None:
    """Confere se as skills da matriz constam no contrato global do repositório."""
    repo_root = _get_repo_root()
    declared = _declared_global_skills(repo_root / "AGENTS.md")
    rows = _parse_matrix_rows(repo_root / "docs" / "agent-coverage.md")
    matrix_skills = {
        skill for _, _, _, skill_col in rows for skill in re.findall(r"`([^`]+)`", skill_col) if skill != "—"
    }

    assert matrix_skills
    assert matrix_skills <= declared, f"Skills sem declaração em AGENTS.md: {sorted(matrix_skills - declared)}"


def test_global_skill_catalog_if_configured() -> None:
    """Valida a instalação das skills declaradas quando o catálogo é indicado."""
    configured = os.getenv("AGENT_GLOBAL_SKILLS_DIR")
    if configured is None:
        return

    assert configured.strip(), "AGENT_GLOBAL_SKILLS_DIR está vazia"
    catalog = Path(configured).expanduser()
    assert catalog.is_dir(), f"Catálogo global inexistente: {catalog}"
    declared = _declared_global_skills(_get_repo_root() / "AGENTS.md")
    missing = sorted(skill for skill in declared if not (catalog / skill / "SKILL.md").is_file())
    assert not missing, f"Skills ausentes do catálogo global {catalog}: {missing}"


def test_local_skill_directory_contains_only_readme() -> None:
    """Restringe .agents/skills ao aviso do catálogo global."""
    skills_dir = _get_repo_root() / ".agents" / "skills"
    assert not skills_dir.is_symlink()
    entries = list(skills_dir.iterdir())
    assert [entry.name for entry in entries] == ["README.md"]
    assert entries[0].is_file()
    assert not entries[0].is_symlink()


def test_agent_entrypoints_match() -> None:
    """Mantém o contrato de entrada idêntico para AGENTS e Gemini."""
    repo_root = _get_repo_root()
    assert (repo_root / "AGENTS.md").read_bytes() == (repo_root / "GEMINI.md").read_bytes()


def test_coverage_matrix_subagents_exist() -> None:
    """Verifica presenca dos subagentes canonicos em .agents/agents."""
    repo_root = _get_repo_root()
    agents_dir = repo_root / ".agents" / "agents"
    assert agents_dir.is_dir()
    expected_agents = {
        "arquiteto-de-software-senior.md",
        "ci-cd-senior.md",
        "devops-azure-senior.md",
        "devops-docker-compose-senior.md",
        "devops-github-actions-senior.md",
        "devops-kubernetes-senior.md",
        "devops-senior.md",
        "devops-terraform-senior.md",
        "engenheiro-de-software-senior.md",
        "logging-senior.md",
        "observabilidade-senior.md",
        "python-senior.md",
        "qa-senior.md",
        "testes-senior.md",
    }
    present_agents = {path.name for path in agents_dir.glob("*.md")}
    assert expected_agents.issubset(present_agents)


def test_agents_harness_structure() -> None:
    """Valida estrutura canonica de .agents e ausencia do diretorio legado .cursor."""
    repo_root = _get_repo_root()
    agents_dir = repo_root / ".agents"
    assert agents_dir.is_dir()
    for item in ("rules", "skills", "agents", "mcp.json"):
        path = agents_dir / item
        assert path.exists(), f"Componente do harness canonico ausente: {path}"
    assert not (repo_root / ".cursor").exists()


def test_mcp_config_valid() -> None:
    """Valida sintaxe JSON e chave raiz mcpServers em .agents/mcp.json."""
    repo_root = _get_repo_root()
    mcp_path = repo_root / ".agents" / "mcp.json"
    assert mcp_path.is_file()
    payload = json.loads(mcp_path.read_text(encoding="utf-8"))
    assert isinstance(payload, dict)
    assert "mcpServers" in payload
