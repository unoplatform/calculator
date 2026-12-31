using Android.App;
using Android.Views;

namespace CalculatorApp.Droid
{
	[Activity(
			MainLauncher = true,
			Exported = true,
			ConfigurationChanges = global::Uno.UI.ActivityHelper.AllConfigChanges,
			WindowSoftInputMode = SoftInput.AdjustPan | SoftInput.StateHidden
		)]
	public class MainActivity : Uno.UI.Runtime.Android.ApplicationActivity
	{
	}
}
