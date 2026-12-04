using System.Windows;
using System.Windows.Input;
using System.Windows.Interop;

namespace OpenUU.Views;

using OpenUU.Client;
using OpenUU.Shared;

public partial class DeviceEditorDialog : Window
{
    public string ResultAlias { get; private set; } = "";
    public string ResultTarget { get; private set; } = "";
    public ushort ResultPort { get; private set; } = 39481;
    public string ResultPassword { get; private set; } = "";
    public string ResultGroup { get; private set; } = "常用";
    public bool ResultFavorite { get; private set; }
    public string ResultNotes { get; private set; } = "";
    private bool _isPasswordRevealed;
    private bool _syncingPw;

    public DeviceEditorDialog(ManagedRemoteDevice? existing = null)
    {
        InitializeComponent();

        SourceInitialized += (_, _) =>
        {
            IntPtr hwnd = new WindowInteropHelper(this).Handle;
            int roundPref = Win32Interop.DWMWCP_ROUND;
            Win32Interop.DwmSetWindowAttribute(hwnd, Win32Interop.DWMWA_WINDOW_CORNER_PREFERENCE, ref roundPref, sizeof(int));
        };

        foreach (var g in DeviceBookStore.DefaultGroups)
            GroupCombo.Items.Add(L10n.DisplayGroupTag(g));

        if (existing != null)
        {
            DialogHeading.Text = L10n.T("editor.edit_heading");
            Title = L10n.T("editor.edit_heading");
            AliasBox.Text = existing.Alias;
            TargetBox.Text = DeviceCodeFormatter.FormatInput(existing.Target);
            PortBox.Text = existing.Port.ToString();
            _syncingPw = true;
            PasswordBox.Text = existing.SavedPassword;
            PasswordSecureBox.Password = existing.SavedPassword;
            _syncingPw = false;
            GroupCombo.Text = L10n.DisplayGroupTag(string.IsNullOrWhiteSpace(existing.GroupTag) ? "常用" : existing.GroupTag);
            NotesBox.Text = existing.Notes;
            FavoriteCheck.IsChecked = existing.IsFavorite;
        }
        else
        {
            GroupCombo.SelectedIndex = 0;
        }

        TargetBox.TextChanged += (_, _) => UpdateSaveEnabled();
        UpdateSaveEnabled();
    }

    private void Header_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
    {
        if (e.ButtonState == MouseButtonState.Pressed)
        {
            try { DragMove(); } catch { }
        }
    }

    private void UpdateSaveEnabled()
    {
        SaveBtn.IsEnabled = !string.IsNullOrEmpty(DeviceCodeFormatter.SanitizeForUse(TargetBox.Text));
    }

    private void PasswordSecureBox_PasswordChanged(object sender, RoutedEventArgs e)
    {
        if (_syncingPw) return;
        _syncingPw = true;
        PasswordBox.Text = PasswordSecureBox.Password;
        _syncingPw = false;
    }

    private void PasswordBox_TextChanged(object sender, System.Windows.Controls.TextChangedEventArgs e)
    {
        if (_syncingPw) return;
        _syncingPw = true;
        PasswordSecureBox.Password = PasswordBox.Text;
        _syncingPw = false;
    }

    private void ToggleDialogPwEyeBtn_Click(object sender, RoutedEventArgs e)
    {
        _isPasswordRevealed = !_isPasswordRevealed;
        PasswordBox.Visibility = _isPasswordRevealed ? Visibility.Visible : Visibility.Collapsed;
        PasswordSecureBox.Visibility = _isPasswordRevealed ? Visibility.Collapsed : Visibility.Visible;
        ToggleDialogPwEyeBtn.Content = _isPasswordRevealed ? "🙈" : "👁";
    }

    private void CancelBtn_Click(object sender, RoutedEventArgs e)
    {
        DialogResult = false;
        Close();
    }

    private void SaveBtn_Click(object sender, RoutedEventArgs e)
    {
        string cleanTarget = DeviceCodeFormatter.SanitizeForUse(TargetBox.Text);
        if (string.IsNullOrEmpty(cleanTarget)) return;

        ResultAlias = AliasBox.Text.Trim();
        ResultTarget = cleanTarget;
        ResultPort = ushort.TryParse(PortBox.Text.Trim(), out ushort p) && p > 0 ? p : (ushort)39481;
        string rawPw = _isPasswordRevealed ? PasswordBox.Text : PasswordSecureBox.Password;
        ResultPassword = rawPw.Trim();
        ResultGroup = L10n.CanonicalGroupTag(GroupCombo.Text);
        ResultFavorite = FavoriteCheck.IsChecked == true;
        ResultNotes = NotesBox.Text.Trim();

        DialogResult = true;
        Close();
    }
}
