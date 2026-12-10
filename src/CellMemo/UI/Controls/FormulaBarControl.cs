using System;
using System.Drawing;
using System.Windows.Forms;
using CellMemo.Services;

namespace CellMemo.UI.Controls
{
    /// <summary>
    /// グリッド上部に配置され、アクティブセルのアドレスと生の数式・テキストを編集できる数式バーコントロール。
    /// </summary>
    public class FormulaBarControl : Control
    {
        private ThemePalette _theme;
        private readonly LocalizationService _loc = LocalizationService.Instance;

        private const int AddressBoxWidth = 72;
        private const int FxBoxWidth = 30;

        private readonly TextBox _formulaBox;
        private string _addressText = "A1";
        private string _lastRawText = string.Empty;

        public event EventHandler<string>? FormulaCommitted;
        public event EventHandler? FormulaCancelled;

        public bool HasInputFocus => _formulaBox.Focused || ContainsFocus;

        public FormulaBarControl(ThemePalette theme)
        {
            _theme = theme;

            SetStyle(ControlStyles.AllPaintingInWmPaint |
                     ControlStyles.UserPaint |
                     ControlStyles.OptimizedDoubleBuffer |
                     ControlStyles.ResizeRedraw, true);

            _formulaBox = new TextBox
            {
                BorderStyle = BorderStyle.None,
                Multiline = false
            };
            _formulaBox.KeyDown += OnFormulaBoxKeyDown;
            Controls.Add(_formulaBox);

            Height = 28;
            ApplyTheme();
            UpdateLabels();
            LayoutInputBox();
        }

        public void SetTheme(ThemePalette theme)
        {
            _theme = theme;
            ApplyTheme();
            LayoutInputBox();
            Invalidate();
        }

        public void UpdateLabels()
        {
            _formulaBox.PlaceholderText = _loc.Get("FormulaBar.Placeholder");
        }

        public void UpdateCellInfo(string addressText, string rawText)
        {
            _addressText = string.IsNullOrEmpty(addressText) ? "A1" : addressText;
            _lastRawText = rawText ?? string.Empty;

            if (!_formulaBox.Focused)
            {
                _formulaBox.Text = _lastRawText;
            }
            Invalidate();
        }

        private void ApplyTheme()
        {
            BackColor = _theme.MenuBarBackground;
            _formulaBox.BackColor = _theme.CellBackground;
            _formulaBox.ForeColor = _theme.TextColor;
            _formulaBox.Font = _theme.DefaultFont;
        }

        private void LayoutInputBox()
        {
            if (_formulaBox == null) return;
            int inputX = AddressBoxWidth + FxBoxWidth + 6;
            int inputW = Math.Max(40, Width - inputX - 8);
            int boxH = Math.Max(16, _formulaBox.PreferredHeight);
            int inputY = Math.Max(2, (Height - boxH) / 2);
            _formulaBox.Bounds = new Rectangle(inputX, inputY, inputW, boxH);
        }

        protected override void OnResize(EventArgs e)
        {
            base.OnResize(e);
            LayoutInputBox();
        }

        private void OnFormulaBoxKeyDown(object? sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.Handled = true;
                e.SuppressKeyPress = true;
                string committed = _formulaBox.Text;
                _lastRawText = committed;
                FormulaCommitted?.Invoke(this, committed);
            }
            else if (e.KeyCode == Keys.Escape)
            {
                e.Handled = true;
                e.SuppressKeyPress = true;
                _formulaBox.Text = _lastRawText;
                FormulaCancelled?.Invoke(this, EventArgs.Empty);
            }
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            base.OnPaint(e);
            var g = e.Graphics;
            g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit;

            // バー背景
            g.FillRectangle(_theme.MenuBarBrush, ClientRectangle);

            // 入力エリア背景（エディタ部）
            int inputAreaX = AddressBoxWidth + FxBoxWidth;
            var inputAreaRect = new Rectangle(inputAreaX, 2, Math.Max(0, Width - inputAreaX - 4), Height - 5);
            g.FillRectangle(_theme.CellBrush, inputAreaRect);

            // アドレス領域描画
            var addrRect = new Rectangle(0, 0, AddressBoxWidth, Height - 1);
            TextRenderer.DrawText(g, _addressText, _theme.HeaderFont, addrRect, _theme.TextColor,
                TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis);

            // 縦セパレータ 1
            g.DrawLine(_theme.SeparatorPen, AddressBoxWidth, 4, AddressBoxWidth, Height - 5);

            // fx ラベル描画
            var fxRect = new Rectangle(AddressBoxWidth, 0, FxBoxWidth, Height - 1);
            TextRenderer.DrawText(g, "fx", _theme.HeaderActiveFont, fxRect, _theme.AccentGreen,
                TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);

            // 縦セパレータ 2
            g.DrawLine(_theme.SeparatorPen, inputAreaX, 0, inputAreaX, Height - 1);

            // 下辺境界線
            g.DrawLine(_theme.BorderPen, 0, Height - 1, Width, Height - 1);
        }

        protected override void WndProc(ref Message m)
        {
            const int WM_NCHITTEST = 0x0084;
            const int HTTRANSPARENT = -1;

            if (m.Msg == WM_NCHITTEST)
            {
                Form? form = FindForm();
                if (form != null && form.WindowState == FormWindowState.Normal)
                {
                    int screenX = unchecked((short)(long)m.LParam);
                    int screenY = unchecked((short)((long)m.LParam >> 16));
                    Point ptForm = form.PointToClient(new Point(screenX, screenY));
                    int border = 12;
                    if (ptForm.X <= border || ptForm.X >= form.ClientSize.Width - border)
                    {
                        m.Result = (IntPtr)HTTRANSPARENT;
                        return;
                    }
                }
            }

            base.WndProc(ref m);
        }
    }
}
