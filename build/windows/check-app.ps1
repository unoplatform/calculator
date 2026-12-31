# Starts the application and uses it through UI Automation, as a screen reader does.
# Usage: check-app.ps1 <path of Calculator.exe>
param([Parameter(Mandatory)][string]$Path)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes

$errors = Join-Path ([IO.Path]::GetTempPath()) 'calculator-stderr.txt'
$app = Start-Process $Path -WorkingDirectory (Split-Path $Path) -RedirectStandardError $errors -PassThru
$null = $app.Handle # Keeps the exit code available

function Assert-Running {
	if ($app.HasExited) {
		Get-Content $errors | Select-Object -First 40 | Write-Host
		throw "The application stopped, with exit code 0x$('{0:X8}' -f $app.ExitCode)"
	}
}

try {
	$window = $null
	for ($i = 0; $i -lt 60 -and -not $window; $i++) {
		Start-Sleep -Milliseconds 500
		Assert-Running
		$app.Refresh()
		if ($app.MainWindowHandle -ne 0) { $window = [Windows.Automation.AutomationElement]::FromHandle($app.MainWindowHandle) }
	}
	if (-not $window) { throw 'The window did not open' }

	# The application only raises notifications when a client listens to events
	$handler = [Windows.Automation.AutomationEventHandler] { }
	[Windows.Automation.Automation]::AddAutomationEventHandler([Windows.Automation.InvokePattern]::InvokedEvent, $window, 'Subtree', $handler)

	function Find-Element($id) {
		$condition = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::AutomationIdProperty, $id)
		for ($i = 0; $i -lt 40; $i++) {
			Assert-Running
			$element = $window.FindFirst('Descendants', $condition)
			if ($element) { return $element }
			Start-Sleep -Milliseconds 500
		}
		throw "The element $id was not found"
	}

	foreach ($id in 'clearButton', 'num7Button', 'plusButton', 'num3Button', 'equalButton') {
		(Find-Element $id).GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
		Start-Sleep -Milliseconds 700
	}

	$result = (Find-Element 'CalculatorResults').Current.Name
	Write-Host "Result of 7 + 3: $result"
	if ($result -notmatch '\b10\b') { throw 'The result is not correct' }

	# The notifications are raised later, by a timer
	Start-Sleep -Seconds 10
	Assert-Running
	Write-Host 'The application is running'
}
finally {
	if (-not $app.HasExited) { $app.Kill() }
}
