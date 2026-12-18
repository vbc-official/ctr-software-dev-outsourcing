#!/usr/bin/env python3
"""Python runner and input validator for ctr-software-dev-outsourcing."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "105",
  "slug": "ctr-software-dev-outsourcing",
  "title": "Soạn thảo Hợp đồng phát triển phần mềm và bàn giao quyền sở hữu mã nguồn",
  "description": "Soạn thảo Hợp đồng gia công, phát triển phần mềm theo yêu cầu (Software Outsourcing/Development), bảo vệ quyền sở hữu trí tuệ (IP), bàn giao mã nguồn (Source Code), quy trình nghiệm thu UAT và bảo hành lỗi (Bug fixing).",
  "category": "Hợp đồng B2B & Hành chính Nghị định 30/2020",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "Thông tin Chủ đầu tư & Nhà thầu IT",
      "detail": "Tên pháp nhân, MST, người đại diện, đầu mối Quản lý dự án (PM) hai bên."
    },
    {
      "field": "Phạm vi công việc (SOW / SRS)",
      "detail": "Danh sách tính năng, nền tảng (Web/iOS/Android), tài liệu đặc tả yêu cầu kỹ thuật."
    },
    {
      "field": "Lộ trình & Mốc bàn giao (Milestones)",
      "detail": "Giai đoạn UI/UX, Backend/Frontend, UAT, Go-live và thời gian mỗi giai đoạn."
    },
    {
      "field": "Cơ chế thanh toán theo Milestone",
      "detail": "Tỷ lệ tạm ứng, thanh toán theo từng đợt nghiệm thu và giữ lại bảo hành (nếu có)."
    },
    {
      "field": "Chính sách IP & Bảo hành",
      "detail": "Chuyển giao 100% mã nguồn hay giữ lại Core framework; thời gian bảo hành lỗi (3-12 tháng)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Khóa phạm vi công việc (Scope) và quy trình Change Request (CR)",
      "actions": [
        "Đính kèm tài liệu đặc tả tính năng (SOW/SRS) làm Phụ lục không thể tách rời của hợp đồng.",
        "Thiết lập cơ chế Yêu cầu thay đổi (Change Request): Mọi tính năng phát sinh ngoài SOW phải báo giá nhân công (man-day) và gia hạn tiến độ bằng văn bản."
      ]
    },
    {
      "stepTitle": "Thiết kế quy trình kiểm thử và nghiệm thu (UAT)",
      "actions": [
        "Quy định số ngày Chủ đầu tư kiểm thử UAT sau khi Nhà thầu bàn giao bản Staging (thường 05-10 ngày làm việc).",
        "Áp dụng quy tắc 'Nghiệm thu mặc nhiên' (Deemed Acceptance) có kiểm soát: Nếu hết thời hạn UAT mà Chủ đầu tư không phản hồi lỗi bằng văn bản thì coi như đạt, trừ lỗi nghiêm trọng."
      ]
    },
    {
      "stepTitle": "Chuyển giao quyền sở hữu trí tuệ (IP) và Mã nguồn",
      "actions": [
        "Quy định rõ toàn bộ quyền tài sản đối với mã nguồn, thiết kế UI/UX, cơ sở dữ liệu thuộc về Chủ đầu tư ngay sau khi thanh toán đủ theo từng mốc hoặc toàn bộ hợp đồng.",
        "Phân tách rõ 'Background IP' (thư viện/module có sẵn của Nhà thầu được cấp quyền sử dụng vĩnh viễn không độc quyền) và 'Foreground IP' (mã nguồn viết riêng chuyển giao toàn bộ)."
      ]
    },
    {
      "stepTitle": "Quy định danh mục bàn giao (Deliverables) và Bảo mật dữ liệu",
      "actions": [
        "Liệt kê đầy đủ tài sản bàn giao: Source code trên Git, tài liệu kiến trúc, script triển khai, tài khoản quản trị, tài liệu hướng dẫn sử dụng.",
        "Bổ sung nghĩa vụ bảo mật mã nguồn, API key và tuân thủ Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15 & Nghị định 356/2025/NĐ-CP nếu Nhà thầu tiếp cận dữ liệu khách hàng thật."
      ]
    },
    {
      "stepTitle": "Phân loại lỗi và Cam kết bảo hành (SLA Bug Fixing)",
      "actions": [
        "Phân loại mức độ lỗi (Severity 1: Sập hệ thống, S2: Hỏng tính năng chính, S3: Lỗi giao diện/nhỏ) kèm thời gian phản hồi và khắc phục.",
        "Phân biệt rõ 'Lỗi kỹ thuật (Bug)' được sửa miễn phí trong thời gian bảo hành và 'Nâng cấp tính năng mới' tính phí riêng."
      ]
    }
  ],
  "rules": [
    "Thanh toán nên gắn liền với điều kiện bàn giao mã nguồn: Chỉ chuyển giao quyền sở hữu IP hoàn toàn sau khi thanh toán đủ 100% giá trị mốc Go-live.",
    "Quy tắc phân loại lỗi bảo hành: Lỗi P1 (Critical) phản hồi trong 2-4 giờ, khắc phục trong 24 giờ; Lỗi P2 (Major) khắc phục trong 48-72 giờ.",
    "Thư viện mã nguồn mở (Open Source): Nhà thầu phải cam kết không dùng thư viện có giấy phép lây nhiễm (như GPL) nếu Chủ đầu tư muốn giữ bí mật thương mại phần mềm."
  ],
  "pitfalls": [
    "Không tách Background IP và Foreground IP dẫn đến Nhà thầu bị cấm tái sử dụng các hàm cơ bản cho dự án khác, hoặc Chủ đầu tư không chạy được code vì thiếu thư viện nền.",
    "Thiếu quy trình Change Request khiến dự án bị phình phạm vi (Scope Creep), trễ hạn kéo dài không xác định lỗi của bên nào.",
    "Chỉ quy định 'bàn giao phần mềm hoàn chỉnh' mà quên liệt kê bàn giao quyền sở hữu tài khoản Apple Store/Google Play, Git repository và tài liệu kỹ thuật."
  ],
  "checklist": [
    "Hợp đồng phát triển phần mềm đầy đủ điều khoản IP, UAT, CR và bảo hành.",
    "Phụ lục Phạm vi công việc (SOW) và lộ trình thanh toán theo Milestone.",
    "Bảng phân loại mức độ lỗi và cam kết thời gian xử lý trong thời gian bảo hành.",
    "Danh mục tài sản mã nguồn và tài liệu bàn giao khi kết thúc hợp đồng."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
