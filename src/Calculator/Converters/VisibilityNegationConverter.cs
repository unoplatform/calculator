// Copyright (c) Microsoft Corporation. All rights reserved.
// Licensed under the MIT License.

using System;
using System.Collections.Generic;
using System.Text;
using Microsoft.UI.Xaml.Interop;
using Windows.Foundation.Metadata;
using Microsoft.UI.Xaml.Data;
using Microsoft.UI.Xaml;

namespace CalculatorApp.Common
{
	[WebHostHidden]
	public sealed class VisibilityNegationConverter : IValueConverter
	{
		public object Convert(object value, Type targetType, object parameter, String language)
		{
			var boxedVisibility = (Visibility)value;
			Visibility visibility = Visibility.Collapsed;

			if (boxedVisibility == Visibility.Collapsed)
			{
				visibility = Visibility.Visible;
			}

			return visibility;
		}

		public object ConvertBack(Object value, Type targetType, Object parameter, String language)
		{
			return Convert(value, targetType, parameter, language);
		}
	}
}
