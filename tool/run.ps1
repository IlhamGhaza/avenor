param(
  [ValidateSet('field', 'admin')]
  [string]$App = 'field',

  [ValidateSet('dev', 'staging', 'prod')]
  [string]$Env = 'dev',

  [ValidateSet('real', 'fake')]
  [string]$Mode = 'real'
)

$ErrorActionPreference = 'Stop'

if ($Mode -eq 'fake' -and $Env -ne 'dev') {
  throw 'Fake mode is only allowed in dev (ADR-009).'
}

$envCap = $Env.Substring(0, 1).ToUpper() + $Env.Substring(1)
$flavor = "$App$envCap"

if ($Mode -eq 'fake') {
  $target = "lib/main_${App}_fake.dart"
  $envFile = "env/dev_fake.json"
} else {
  $target = "lib/main_${App}.dart"
  $envFile = "env/${Env}.json"
}

flutter run --flavor $flavor -t $target --dart-define-from-file=$envFile
