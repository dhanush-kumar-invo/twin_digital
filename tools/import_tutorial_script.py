"""Import approved tutorial rows into an existing lessons document."""
import argparse
import csv
import datetime
import json
import pathlib
import re


def import_rows(lessons, components, rows):
    modules = {lesson["id"]: lesson for lesson in lessons["lessons"]}
    known = {component["id"] for component in components["components"]}
    seen = set()
    for number, row in enumerate(rows, 2):
        def reject(message):
            raise ValueError(f"Row {number}: {message}")

        for field in ("narration_text", "source_url", "approver"):
            if not (row.get(field) or "").strip():
                reject(f"{field} is required")
        approval_date = row.get("approval_date") or ""
        try:
            if not re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", approval_date):
                raise ValueError
            datetime.date.fromisoformat(approval_date)
        except ValueError:
            reject("approval_date must be a real YYYY-MM-DD date")
        module = modules.get(row.get("lesson_id"))
        index = row.get("step_no") or ""
        if not module or not re.fullmatch(r"[1-9][0-9]*", index) or int(index) > len(module["steps"]):
            reject("unknown lesson_id or step_no")
        key = (row["lesson_id"], index)
        if key in seen:
            reject("duplicate lesson_id and step_no")
        seen.add(key)
        component_ids = [item.strip() for item in (row.get("component_ids") or "").split(";")]
        for component_id in component_ids:
            if component_id not in known:
                reject(f"unknown component ID {component_id!r}")
        if len(component_ids) != 1:
            reject("each step requires one focus component ID")
        step = module["steps"][int(index) - 1]
        if step.get("approver"):
            reject("step already has approved narration")
        step.update(component_id=component_ids[0], **{
            field: row[field].strip()
            for field in ("narration_text", "source_url", "approver", "approval_date")
        })
    return lessons


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("package", type=pathlib.Path)
    parser.add_argument("csv", type=pathlib.Path)
    args = parser.parse_args()
    path = args.package / "lessons.json"
    try:
        lessons = json.loads(path.read_text(encoding="utf-8"))
        components = json.loads((args.package / "components.json").read_text(encoding="utf-8"))
        with args.csv.open(encoding="utf-8-sig", newline="") as file:
            result = import_rows(lessons, components, csv.DictReader(file))
        staged = path.with_suffix(".json.new")
        with staged.open("x", encoding="utf-8") as file:
            json.dump(result, file, ensure_ascii=False, indent=2)
            file.write("\n")
        staged.replace(path)
    except (OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
