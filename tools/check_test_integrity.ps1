param(
	[string]$BaseRef = "main",
	[string]$RepositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$testRoot = Join-Path $RepositoryRoot "tests"
$baseFiles = & git -C $RepositoryRoot ls-tree -r --name-only $BaseRef -- tests | Where-Object { $_.EndsWith(".gd") }
if ($LASTEXITCODE -ne 0) { throw "Could not list test scripts from '$BaseRef'." }
$baseText = foreach ($relativePath in $baseFiles) {
	& git -C $RepositoryRoot show ("{0}:{1}" -f $BaseRef, $relativePath)
	if ($LASTEXITCODE -ne 0) { throw "Could not read '$relativePath' from '$BaseRef'." }
}
$currentText = Get-ChildItem -LiteralPath $testRoot -Recurse -File -Filter "*.gd" | ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }
$functionPattern = '(?m)^\s*func\s+test_[A-Za-z0-9_]+\s*\('
$assertPattern = '\bassert_[A-Za-z0-9_]+\s*\('
$baseFunctions = ([regex]::Matches(($baseText -join "`n"), $functionPattern)).Count
$currentFunctions = ([regex]::Matches(($currentText -join "`n"), $functionPattern)).Count
$baseAssertions = ([regex]::Matches(($baseText -join "`n"), $assertPattern)).Count
$currentAssertions = ([regex]::Matches(($currentText -join "`n"), $assertPattern)).Count

"BASE_REF: $BaseRef"
"BASE_TEST_FUNCTIONS: $baseFunctions"
"CURRENT_TEST_FUNCTIONS: $currentFunctions"
"BASE_ASSERT_CALLS: $baseAssertions"
"CURRENT_ASSERT_CALLS: $currentAssertions"
if ($currentFunctions -lt $baseFunctions -or $currentAssertions -lt $baseAssertions) {
	"FAIL: test function count or assert call count dropped against $BaseRef."
	exit 1
}
"PASS: test function and assert call counts do not drop below $BaseRef."
