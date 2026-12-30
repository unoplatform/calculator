// Copyright (c) Microsoft Corporation. All rights reserved.
// Licensed under the MIT License.

using CalculatorApp.Common;
using System;

namespace CalculatorApp
{
    namespace Converters
    {
        [Microsoft.UI.Xaml.Data.Bindable]
        public sealed class ExpressionItemTemplateSelector : Microsoft.UI.Xaml.Controls.DataTemplateSelector
        {
            protected override Microsoft.UI.Xaml.DataTemplate SelectTemplateCore(object item, Microsoft.UI.Xaml.DependencyObject container)
            {
                DisplayExpressionToken token = (DisplayExpressionToken)(item);
                if (token != null)
                {
                    Common.TokenType type = token.Type;

                    switch (type)
                    {
                        case TokenType.Operator:
                            return m_operatorTemplate;
                        case TokenType.Operand:
                            return m_operandTemplate;
                        case TokenType.Separator:
                            return m_separatorTemplate;
                        default:
                            throw new Exception("Invalid token type");
                    }
                }

                return m_separatorTemplate;
            }

            public Microsoft.UI.Xaml.DataTemplate OperatorTemplate
            {
                get => m_operatorTemplate;
                set => m_operatorTemplate = value;
            }

            public Microsoft.UI.Xaml.DataTemplate OperandTemplate
            {
                get => m_operandTemplate;
                set => m_operandTemplate = value;
            }

            public Microsoft.UI.Xaml.DataTemplate SeparatorTemplate
            {
                get => m_separatorTemplate;
                set => m_separatorTemplate = value;
            }

            private Microsoft.UI.Xaml.DataTemplate m_operatorTemplate;
            private Microsoft.UI.Xaml.DataTemplate m_operandTemplate;
            private Microsoft.UI.Xaml.DataTemplate m_separatorTemplate;
        };
    }
}
