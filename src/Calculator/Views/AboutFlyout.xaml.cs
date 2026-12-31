using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Runtime.InteropServices.WindowsRuntime;
using Windows.ApplicationModel;
using Windows.ApplicationModel.Resources;
using Windows.Foundation;
using Windows.Foundation.Collections;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Controls.Primitives;
using Microsoft.UI.Xaml.Data;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Navigation;

// The User Control item template is documented at https://go.microsoft.com/fwlink/?LinkId=234236

namespace CalculatorApp
{
	public sealed partial class AboutFlyout : UserControl
	{
		public AboutFlyout()
		{
			this.InitializeComponent();
			PopulateStrings();
		}

		private void PopulateStrings()
		{
			var resourceLoader = Windows.ApplicationModel.Resources.ResourceLoader.GetForViewIndependentUse();
			Header.Text = resourceLoader.GetString("AboutButton/Content");
			AboutNVControlCopyrightRun.Text = "© 2023 Uno Platform inc. All rights reserved.";
			AboutMSControlCopyrightRun.Text = resourceLoader.GetString("AboutControlCopyright")?.Replace("%1", "2019");

			AboutFlyoutVersion.Text = GetAppVersion();
		}

		private string GetAppVersion()
		{
			var application = Application.Current;
			var assembly = application.GetType().GetTypeInfo().Assembly;

			if (assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>() is AssemblyInformationalVersionAttribute aiva)
			{
				return $"Version {aiva.InformationalVersion}";
			}
			else
			{
				var version = Package.Current.Id.Version;
				return $"Version {version.Major}.{version.Minor}.{version.Build}.{version.Revision}";
			}
		}
	}
}






