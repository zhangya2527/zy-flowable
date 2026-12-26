# -*- coding: utf-8 -*-
"""将 PBS 源系统职位全量数据映射为当前项目 sys_position 的导入 SQL（可复现）。"""
import json

TEMP = "C:/Users/lii10/AppData/Local/Temp"
OUT = "D:/ruoyi-flowable/sql/2026-12-23-pbs-positions-data.sql"


def q(s):
    return "'" + str(s or "").replace("\\", "\\\\").replace("'", "''") + "'"


def load_rows(path, cols):
    rows = []
    for line in open(path, encoding="utf-8").read().splitlines()[1:]:
        parts = line.split("\t")
        if len(parts) < len(cols):
            continue
        rows.append(dict(zip(cols, parts[:len(cols)])))
    return rows


def main():
    positions = json.load(open(TEMP + "/pbs_positions.json", encoding="utf-8"))
    companies = load_rows(TEMP + "/org_company.txt", ["id", "comp_name"])
    departments = load_rows(TEMP + "/org_dept.txt", ["id", "company_id", "dept_name"])

    comp_by_name = {c["comp_name"]: int(c["id"]) for c in companies}
    dept_by_key = {}
    for d in departments:
        key = (d["dept_name"], d["company_id"])
        dept_by_key.setdefault(key, int(d["id"]))
    dept_by_name = {}
    for d in departments:
        dept_by_name.setdefault(d["dept_name"], int(d["id"]))

    # 按公司+职位名解析上级职位ID（实测156条全部唯一匹配）
    parent_by_key = {}
    for p in positions:
        parent_by_key.setdefault((p["compname"], p["posname"]), int(p["posid"]))

    lines = [
        "-- 职位管理业务数据全量复刻：来源 PBS 系统 /pbsbpm/organization/position.do",
        "-- 共 %d 条，公司/部门ID关联 org_company / org_department，上级职位ID关联 sys_position.position_id" % len(positions),
        "SET NAMES utf8mb4;",
        "DELETE FROM sys_position_user;",
        "DELETE FROM sys_position;",
        "INSERT INTO sys_position(position_id, position_name, parent_id, parent_name_snapshot, dept_id, company_id, employee_names_snapshot, is_virtual, order_num, status, create_by, create_time) VALUES",
    ]
    values = []
    unmatched_comp = 0
    unmatched_dept = 0
    unmatched_parent = 0
    for idx, p in enumerate(positions, 1):
        cid = comp_by_name.get(p["compname"])
        if cid is None:
            unmatched_comp += 1
        did = dept_by_key.get((p["deptname"], str(cid))) if cid else None
        if did is None:
            did = dept_by_name.get(p["deptname"])
        if did is None:
            unmatched_dept += 1
        pid = parent_by_key.get((p["compname"], p["pposname"])) if p["pposname"] else 0
        if p["pposname"] and pid is None:
            unmatched_parent += 1
        vals = [
            str(int(p["posid"])),
            q(p["posname"]),
            str(pid or 0),
            q(p["pposname"]),
            "NULL" if did is None else str(did),
            "NULL" if cid is None else str(cid),
            q(p["usersname"]),
            q(p["isVirtual"]),
            str(idx),
            "'0'",
            "'admin'",
            "sysdate()",
        ]
        values.append("(" + ", ".join(vals) + ")")
    lines.append(",\n".join(values) + ";")
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("generated", len(values), "rows ->", OUT)
    print("unmatched company/dept/parent:", unmatched_comp, unmatched_dept, unmatched_parent)


if __name__ == "__main__":
    main()
