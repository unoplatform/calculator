// Copyright (c) Microsoft Corporation. All rights reserved.
// Licensed under the MIT License.

using System;
using System.Collections.Generic;
using System.Text;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Automation.Peers;
using Microsoft.UI.Xaml.Controls;
using CalculatorApp.ViewModel;

namespace CalculatorApp.Controls
{
	public partial class SupplementaryItemsControl : ItemsControl
	{
		// PROTECTED 
		protected override DependencyObject GetContainerForItemOverride()
		{
            return new SupplementaryContentPresenter();
        }

        protected override void PrepareContainerForItemOverride(DependencyObject element, Object item)
		{ 
            base.PrepareContainerForItemOverride(element, item);

			var supplementaryResult = (SupplementaryResult)(item);
			if (supplementaryResult != null)
			{
				AutomationProperties.SetName(element, supplementaryResult.GetLocalizedAutomationName());
			}
		}
    }

	public sealed partial class SupplementaryContentPresenter : ContentPresenter
	{

		protected override AutomationPeer OnCreateAutomationPeer()
		{
            return null;
		}
	}

	public sealed partial class SupplementaryContentPresenterAP : FrameworkElementAutomationPeer
    {
        protected override AutomationControlType GetAutomationControlTypeCore()
        {
            return AutomationControlType.Text;
        }

		protected override IList<AutomationPeer> GetChildrenCore()
        {
            return null;
        }

		internal SupplementaryContentPresenterAP(SupplementaryContentPresenter owner) :
			base(owner)
        {
		}
	}
}
