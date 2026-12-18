<#
.SYNOPSIS
PowerShell runner for standalone skill repository ctr-software-dev-outsourcing.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/ctr-software-dev-outsourcing'
)

$ErrorActionPreference = 'Stop'
$SkillId = '105'
$SkillSlug = 'ctr-software-dev-outsourcing'
$RepoUrl = 'https://github.com/vbc-official/ctr-software-dev-outsourcing.git'

$RequiredInputs = @(
    @{ Field = 'Thông tin Chủ đầu tư & Nhà thầu IT'; Detail = 'Tên pháp nhân, MST, người đại diện, đầu mối Quản lý dự án (PM) hai bên.' },
    @{ Field = 'Phạm vi công việc (SOW / SRS)'; Detail = 'Danh sách tính năng, nền tảng (Web/iOS/Android), tài liệu đặc tả yêu cầu kỹ thuật.' },
    @{ Field = 'Lộ trình & Mốc bàn giao (Milestones)'; Detail = 'Giai đoạn UI/UX, Backend/Frontend, UAT, Go-live và thời gian mỗi giai đoạn.' },
    @{ Field = 'Cơ chế thanh toán theo Milestone'; Detail = 'Tỷ lệ tạm ứng, thanh toán theo từng đợt nghiệm thu và giữ lại bảo hành (nếu có).' },
    @{ Field = 'Chính sách IP & Bảo hành'; Detail = 'Chuyển giao 100% mã nguồn hay giữ lại Core framework; thời gian bảo hành lỗi (3-12 tháng).' }
)
$Checklist = @(
    'Hợp đồng phát triển phần mềm đầy đủ điều khoản IP, UAT, CR và bảo hành.',
    'Phụ lục Phạm vi công việc (SOW) và lộ trình thanh toán theo Milestone.',
    'Bảng phân loại mức độ lỗi và cam kết thời gian xử lý trong thời gian bảo hành.',
    'Danh mục tài sản mã nguồn và tài liệu bàn giao khi kết thúc hợp đồng.'
)

$WorkflowSteps = @(
    @{ Step = 'Khóa phạm vi công việc (Scope) và quy trình Change Request (CR)'; Actions = @('Đính kèm tài liệu đặc tả tính năng (SOW/SRS) làm Phụ lục không thể tách rời của hợp đồng.', 'Thiết lập cơ chế Yêu cầu thay đổi (Change Request): Mọi tính năng phát sinh ngoài SOW phải báo giá nhân công (man-day) và gia hạn tiến độ bằng văn bản.') },
    @{ Step = 'Thiết kế quy trình kiểm thử và nghiệm thu (UAT)'; Actions = @('Quy định số ngày Chủ đầu tư kiểm thử UAT sau khi Nhà thầu bàn giao bản Staging (thường 05-10 ngày làm việc).', 'Áp dụng quy tắc ''Nghiệm thu mặc nhiên'' (Deemed Acceptance) có kiểm soát: Nếu hết thời hạn UAT mà Chủ đầu tư không phản hồi lỗi bằng văn bản thì coi như đạt, trừ lỗi nghiêm trọng.') },
    @{ Step = 'Chuyển giao quyền sở hữu trí tuệ (IP) và Mã nguồn'; Actions = @('Quy định rõ toàn bộ quyền tài sản đối với mã nguồn, thiết kế UI/UX, cơ sở dữ liệu thuộc về Chủ đầu tư ngay sau khi thanh toán đủ theo từng mốc hoặc toàn bộ hợp đồng.', 'Phân tách rõ ''Background IP'' (thư viện/module có sẵn của Nhà thầu được cấp quyền sử dụng vĩnh viễn không độc quyền) và ''Foreground IP'' (mã nguồn viết riêng chuyển giao toàn bộ).') },
    @{ Step = 'Quy định danh mục bàn giao (Deliverables) và Bảo mật dữ liệu'; Actions = @('Liệt kê đầy đủ tài sản bàn giao: Source code trên Git, tài liệu kiến trúc, script triển khai, tài khoản quản trị, tài liệu hướng dẫn sử dụng.', 'Bổ sung nghĩa vụ bảo mật mã nguồn, API key và tuân thủ Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15 & Nghị định 356/2025/NĐ-CP nếu Nhà thầu tiếp cận dữ liệu khách hàng thật.') },
    @{ Step = 'Phân loại lỗi và Cam kết bảo hành (SLA Bug Fixing)'; Actions = @('Phân loại mức độ lỗi (Severity 1: Sập hệ thống, S2: Hỏng tính năng chính, S3: Lỗi giao diện/nhỏ) kèm thời gian phản hồi và khắc phục.', 'Phân biệt rõ ''Lỗi kỹ thuật (Bug)'' được sửa miễn phí trong thời gian bảo hành và ''Nâng cấp tính năng mới'' tính phí riêng.') }
)
$Rules = @(
    'Thanh toán nên gắn liền với điều kiện bàn giao mã nguồn: Chỉ chuyển giao quyền sở hữu IP hoàn toàn sau khi thanh toán đủ 100% giá trị mốc Go-live.',
    'Quy tắc phân loại lỗi bảo hành: Lỗi P1 (Critical) phản hồi trong 2-4 giờ, khắc phục trong 24 giờ; Lỗi P2 (Major) khắc phục trong 48-72 giờ.',
    'Thư viện mã nguồn mở (Open Source): Nhà thầu phải cam kết không dùng thư viện có giấy phép lây nhiễm (như GPL) nếu Chủ đầu tư muốn giữ bí mật thương mại phần mềm.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Soạn thảo Hợp đồng phát triển phần mềm và bàn giao quyền sở hữu mã nguồn'
            Category = 'Hợp đồng B2B & Hành chính Nghị định 30/2020'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
