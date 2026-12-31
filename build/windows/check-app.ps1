# Starts the application and uses it through UI Automation, as a screen reader does.
# Usage: check-app.ps1 <path of Calculator.exe> [path of the screenshot to create]
param([Parameter(Mandatory)][string]$Path, [string]$Screenshot)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes

Add-Type -Namespace Calculator -Name Mouse -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr window);'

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

	# Part of the styles: it is missing when too much is trimmed
	$null = Find-Element 'TogglePaneButton'

	# Text under the mouse is announced a moment later, by a timer
	$null = [Calculator.Mouse]::SetForegroundWindow($app.MainWindowHandle)
	for ($i = 0; $i -lt 3; $i++) {
		foreach ($id in 'num7Button', 'num3Button', 'CalculatorResults', 'plusButton') {
			$area = (Find-Element $id).Current.BoundingRectangle
			$null = [Calculator.Mouse]::SetCursorPos($area.X + $area.Width / 2 - 2, $area.Y + $area.Height / 2)
			Start-Sleep -Milliseconds 100
			$null = [Calculator.Mouse]::SetCursorPos($area.X + $area.Width / 2, $area.Y + $area.Height / 2)
			Start-Sleep -Milliseconds 700
		}
	}

	if ($Screenshot) {
		Add-Type -AssemblyName System.Drawing
		$area = $window.Current.BoundingRectangle
		$bitmap = [Drawing.Bitmap]::new([int]$area.Width, [int]$area.Height)
		[Drawing.Graphics]::FromImage($bitmap).CopyFromScreen([int]$area.X, [int]$area.Y, 0, 0, $bitmap.Size)
		$bitmap.Save($Screenshot)
	}

	Start-Sleep -Seconds 3
	Assert-Running
	Write-Host 'The application is running'
}
finally {
	if (-not $app.HasExited) { $app.Kill() }
}
