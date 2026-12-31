using System;
using System.Collections.Generic;
using System.Numerics;
using System.Runtime.InteropServices.WindowsRuntime;
using System.Text;
using Windows.Devices.Input;
using Windows.System;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation.Peers;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Data;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;

namespace CalculatorApp.Controls
{
	sealed class OverflowTextBlockAutomationPeer : FrameworkElementAutomationPeer
	{
		public OverflowTextBlockAutomationPeer(OverflowTextBlock owner) :
			base(owner)
		{ }

		override protected AutomationControlType GetAutomationControlTypeCore()
		{
			return AutomationControlType.Text;
		}

		override protected IList<AutomationPeer> GetChildrenCore()
		{
			return null;
		}
	}
}
