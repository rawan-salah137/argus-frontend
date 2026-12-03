# setup-structure.ps1
# Creates the ARGUS folder structure with EMPTY files. Never overwrites existing files.
$ErrorActionPreference = "Stop"

if (-not (Test-Path "package.json") -or -not (Test-Path "src")) {
    Write-Host "Run this from the project root (the folder with package.json and src)." -ForegroundColor Red
    exit 1
}

$script:created = 0
$script:skipped = 0

function New-EmptyFile([string]$Path) {
    $dir = Split-Path $Path -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    if (Test-Path $Path) { $script:skipped++ }
    else { New-Item -ItemType File -Path $Path | Out-Null; $script:created++ }
}

# Plain list of files inside one folder
function New-Files([string]$Base, [string[]]$Names) {
    foreach ($n in $Names) { New-EmptyFile "$Base/$n" }
}

# Shared component: Name/Name.tsx, Name.module.css, Name.types.ts, index.ts
function New-SharedComponents([string]$Base, [string[]]$Names) {
    foreach ($n in $Names) {
        New-EmptyFile "$Base/$n/$n.tsx"
        New-EmptyFile "$Base/$n/$n.module.css"
        New-EmptyFile "$Base/$n/$n.types.ts"
        New-EmptyFile "$Base/$n/index.ts"
    }
}

# Feature component or page: Name/Name.tsx, Name.module.css
function New-FeatureComponents([string]$Base, [string[]]$Names) {
    foreach ($n in $Names) {
        New-EmptyFile "$Base/$n/$n.tsx"
        New-EmptyFile "$Base/$n/$n.module.css"
    }
}

# ============ ROOT / TEAM FILES ============
New-Files "." @(".env.example")
New-Files ".github" @("CODEOWNERS", "pull_request_template.md")
New-Files "docs" @("COMPONENT_CONTRACTS.md", "GIT_WORKFLOW.md", "OPEN_QUESTIONS.md")

# ============ DEV 1: FOUNDATION & ACCESS ============
New-Files "src/app" @("App.tsx", "providers.tsx", "router.tsx", "routes.ts")
New-Files "src/app/guards" @("RequireAuth.tsx", "RequireRole.tsx", "index.ts")
New-Files "src/styles" @("tokens.css", "base.css", "reset.css")
New-Files "src/assets/logo" @(".gitkeep")
New-Files "src/assets/fonts" @(".gitkeep")
New-Files "src/assets/icons" @(".gitkeep")
New-Files "src/lib" @("apiClient.ts", "permissions.ts", "queryKeys.ts", "formatters.ts")
New-Files "src/lib/auth" @("AuthContext.tsx", "useAuth.ts", "tokenStorage.ts", "index.ts")
New-Files "src/dev" @("KitShowcase.tsx")

New-SharedComponents "src/shared/ui" @(
    "Button", "Card", "Input", "Select", "Tabs", "Modal", "Drawer", "Table",
    "Spinner", "Skeleton", "EmptyState", "ErrorState", "ConfirmDialog",
    "TimeAgo", "RoleGate")
New-SharedComponents "src/shared/domain" @(
    "DeviceStatusBadge", "SeverityBadge", "AlertStatusBadge", "MetricValue")
New-SharedComponents "src/shared/layouts" @(
    "AppLayout", "AuthLayout", "Sidebar", "Topbar", "PageHeader")
New-Files "src/shared/ui" @("index.ts")
New-Files "src/shared/domain" @("index.ts")
New-Files "src/shared/layouts" @("index.ts")
New-Files "src/shared/hooks" @(".gitkeep")
New-Files "src/shared" @("index.ts")

New-FeatureComponents "src/features/auth/pages" @("LoginPage", "ForbiddenPage", "NotFoundPage")
New-FeatureComponents "src/features/auth/components" @("LoginForm")
New-Files "src/features/auth/api" @("authApi.ts")
New-Files "src/features/auth/hooks" @("useLogin.ts")
New-Files "src/features/auth" @("routes.ts")
# Settings page [Confirm with team]
New-FeatureComponents "src/features/auth/settings/pages" @("SettingsPage")
New-FeatureComponents "src/features/auth/settings/components" @("ThresholdForm", "StatusLimitsForm")
New-Files "src/features/auth/settings/api" @("settingsApi.ts")
New-Files "src/features/auth/settings/hooks" @("useSettings.ts")

# ============ DEV 2: MONITORING ============
New-FeatureComponents "src/features/dashboard/pages" @("FleetOverviewPage")
New-FeatureComponents "src/features/dashboard/components" @(
    "SummaryStrip", "SummaryTile", "DeviceGrid", "DeviceCard", "RecentAlertsWidget")
New-Files "src/features/dashboard/api" @("devicesApi.ts", "dashboardApi.ts")
New-Files "src/features/dashboard/hooks" @("useDevices.ts", "useFleetSummary.ts", "useRecentAlerts.ts")
New-Files "src/features/dashboard" @("routes.ts")

New-FeatureComponents "src/features/device-details/pages" @("DeviceDetailsPage")
New-FeatureComponents "src/features/device-details/components" @(
    "MetricCard", "TimeRangePicker", "StaleBanner", "DeviceAlertsList")
New-FeatureComponents "src/features/device-details/charts" @("MetricChart", "AnomalyMarker")
New-Files "src/features/device-details/charts" @("chartTheme.ts")
New-Files "src/features/device-details/api" @("metricsApi.ts")
New-Files "src/features/device-details/hooks" @("useDevice.ts", "useMetrics.ts")
New-Files "src/features/device-details" @("routes.ts")

# ============ DEV 3: ALERTS & ADMINISTRATION ============
New-FeatureComponents "src/features/alerts/pages" @("AlertsCenterPage")
New-FeatureComponents "src/features/alerts/components" @(
    "AlertsTable", "AlertFilters", "AlertActions", "AlertDrawer", "AlertDetailsView")
New-FeatureComponents "src/features/alerts/anomalies" @("AnomalyResultsTable")
New-Files "src/features/alerts/api" @("alertsApi.ts", "anomaliesApi.ts")
New-Files "src/features/alerts/hooks" @("useAlerts.ts", "useAlert.ts", "useAlertMutations.ts")
New-Files "src/features/alerts" @("routes.ts")

New-FeatureComponents "src/features/admin/devices/pages" @("AdminDevicesPage")
New-FeatureComponents "src/features/admin/devices/components" @(
    "DevicesAdminTable", "RegisterDeviceForm", "CredentialRevealModal")
New-Files "src/features/admin/devices/api" @("adminDevicesApi.ts")
New-Files "src/features/admin/devices/hooks" @("useAdminDevices.ts")

New-FeatureComponents "src/features/admin/users/pages" @("AdminUsersPage")
New-FeatureComponents "src/features/admin/users/components" @("UsersAdminTable", "RoleSelect")
New-Files "src/features/admin/users/api" @("adminUsersApi.ts")
New-Files "src/features/admin/users/hooks" @("useAdminUsers.ts")

# AI Evaluation Runs [Confirm with team]
New-FeatureComponents "src/features/admin/ai-evaluations/pages" @("EvaluationRunsPage")
New-FeatureComponents "src/features/admin/ai-evaluations/components" @("EvaluationRunsTable")
New-Files "src/features/admin/ai-evaluations/api" @("evaluationsApi.ts")
New-Files "src/features/admin/ai-evaluations/hooks" @("useEvaluationRuns.ts")
New-Files "src/features/admin" @("routes.ts")

# ============ JOINT (agreed together in Phase 0, then frozen) ============
New-Files "src/types" @("enums.ts", "device.ts", "metric.ts", "anomaly.ts", "alert.ts",
                        "user.ts", "evaluation.ts", "index.ts")
New-Files "src/mocks" @("browser.ts")
New-Files "src/mocks/fixtures" @("devices.ts", "metrics.ts", "anomalies.ts", "alerts.ts",
                                 "users.ts", "evaluations.ts", "index.ts")
New-Files "src/mocks/handlers" @("index.ts", "auth.ts",
                                 "dashboard.ts", "metrics.ts",
                                 "alerts.ts", "anomalies.ts", "adminDevices.ts",
                                 "adminUsers.ts", "evaluations.ts")

Write-Host ""
Write-Host "Done. Files created: $script:created | Already existed (skipped): $script:skipped" -ForegroundColor Green