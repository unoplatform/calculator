using CalculatorApp.Common;
using System;
using System.Collections.Generic;
using System.Text;
using Windows.System;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Data;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;

namespace CalculatorApp.Controls
{
	public partial class RadixButton : RadioButton
	{
		public RadixButton()
		{

		}

		internal string GetRawDisplayValue()
		{
			string rawValue = null;
			string radixContent = Content.ToString();
			LocalizationSettings.GetInstance().RemoveGroupSeparators(radixContent, radixContent.Length, ref rawValue);

			return rawValue;
		}
	}
}
