import csv
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / "docs/evidence/phase11-engine-candidate-report.txt"
CSV_PATH = ROOT / "content/open-car/curation.csv"
COMPONENTS_PATH = ROOT / "content/open-car/components.json"
MANIFEST_PATH = ROOT / "content/open-car/package.json"
EMPTY_FIELDS = ("display_name", "category", "description", "source_url", "approver", "approval_date")
CSV_FIELDS = ("component_id", "node_name", "display_name", "category", "description", "source_url", "approver", "approval_date")


def main() -> int:
    report_lines = REPORT.read_text(encoding="utf-8-sig").splitlines()
    header_index = next(i for i, line in enumerate(report_lines) if line.startswith("component_id\t"))
    candidates = []
    for line in report_lines[header_index + 1 :]:
        if line.startswith("CANDIDATE_COUNT:"):
            break
        if line.strip():
            candidates.append(next(csv.reader([line], delimiter="\t")))

    with CSV_PATH.open(encoding="utf-8-sig", newline="") as stream:
        reader = csv.DictReader(stream)
        if tuple(reader.fieldnames or ()) != CSV_FIELDS:
            raise ValueError(f"CSV columns must be: {','.join(CSV_FIELDS)}")
        rows = list(reader)
    components = json.loads(COMPONENTS_PATH.read_text(encoding="utf-8"))["components"]
    components_document = json.loads(COMPONENTS_PATH.read_text(encoding="utf-8"))
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    names_by_id = {entry["id"]: entry["name"] for entry in components}

    if len(rows) != len(candidates):
        raise ValueError(f"Candidate row count {len(candidates)} does not match CSV row count {len(rows)}.")
    for index, (row, candidate) in enumerate(zip(rows, candidates), start=1):
        if row["component_id"] != candidate[0] or row["node_name"] != candidate[1]:
            raise ValueError(f"CSV row {index + 1} does not match its candidate report row.")
        if row["component_id"] not in names_by_id or names_by_id[row["component_id"]] != row["node_name"]:
            raise ValueError(f"CSV row {index + 1} does not match a package component entry.")
        for field in EMPTY_FIELDS:
            if row[field] != "":
                raise ValueError(f"CSV row {index + 1} has an unexpected value in {field}.")

    print(f"CANDIDATE_ROWS: {len(candidates)}")
    print(f"CURATION_ROWS: {len(rows)}")
    print("CSV_COLUMNS: " + ",".join(CSV_FIELDS))
    print("PREFILLED_COLUMNS: component_id,node_name")
    print("OTHER_COLUMNS_EMPTY: true")
    print("NODE_NAME_AND_ID_MATCH: true")
    pending_count = sum(1 for entry in components if entry.get("description") == "pending approval")
    print(f"OPEN_CAR_CONTENT_STATUS: {manifest['content_status']}")
    print(f"OPEN_CAR_PENDING_DESCRIPTIONS: {pending_count}/{len(components)}")
    group = next(group for group in components_document.get("focus_groups", []) if group.get("id") == "engine-bay")
    print(f"ENGINE_BAY_GROUP_LABEL: {group['label']}")
    print(f"ENGINE_BAY_COMPONENT_IDS: {len(group['component_ids'])}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
