using System;
using System.Drawing;
using System.Windows.Forms;
using System.Diagnostics;
using System.IO;
using System.Web.Script.Serialization;
using System.Collections.Generic;

// 定義與 JSON 結構對應的類別
public class MenuItemConfig {
    public string Label { get; set; }
    public string Path { get; set; }
    public List<MenuItemConfig> SubItems { get; set; }
}

public class RootConfig {
    public List<MenuItemConfig> Items { get; set; }
}

public class QuickLaunchApp : ApplicationContext {
    private NotifyIcon trayIcon;
    private ContextMenuStrip menuStrip;
    private string appDirectory = AppDomain.CurrentDomain.BaseDirectory;
    private string jsonPath;

    public QuickLaunchApp() {
        jsonPath = Path.Combine(appDirectory, "menu.json");
        menuStrip = new ContextMenuStrip();
        
        trayIcon = new NotifyIcon();
        trayIcon.Icon = SystemIcons.Shield; 
        trayIcon.ContextMenuStrip = menuStrip; 
        trayIcon.Visible = true;
        trayIcon.Text = "Server Quick Launch";

        menuStrip.Opening += delegate { BuildMenu(); };
        trayIcon.MouseClick += (s, e) => {
            if (e.Button == MouseButtons.Left) {
                var mi = typeof(NotifyIcon).GetMethod("ShowContextMenu", 
                    System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic);
                if (mi != null) mi.Invoke(trayIcon, null);
            }
        };
    }

    private void BuildMenu() {
        menuStrip.Items.Clear();
        try {
            if (!File.Exists(jsonPath)) {
                menuStrip.Items.Add("ERROR: File missing: " + jsonPath);
                return;
            }

            // 強制使用 UTF8 讀取，避免編碼造成解析失敗
            string json = File.ReadAllText(jsonPath, System.Text.Encoding.UTF8);
            JavaScriptSerializer serializer = new JavaScriptSerializer();
            
            // 使用強型別解析
            RootConfig config = serializer.Deserialize<RootConfig>(json);

            if (config != null && config.Items != null && config.Items.Count > 0) {
                ProcessMenuItems(menuStrip.Items, config.Items);
            } else {
                menuStrip.Items.Add("DEBUG: List is empty or parse failed");
            }
        } catch (Exception ex) {
            menuStrip.Items.Add("EXCEPTION: " + ex.Message);
        }
    }

    private void ProcessMenuItems(ToolStripItemCollection collection, List<MenuItemConfig> items) {
        if (items == null) return;
        foreach (var item in items) {
            if (item.Label == "---") {
                collection.Add(new ToolStripSeparator());
                continue;
            }

            ToolStripMenuItem menuItem = new ToolStripMenuItem(item.Label);
            if (item.SubItems != null && item.SubItems.Count > 0) {
                ProcessMenuItems(menuItem.DropDownItems, item.SubItems);
            } else {
                string path = item.Path;
                menuItem.Click += delegate {
                    if (string.IsNullOrEmpty(path)) return;
                    if (path.ToUpper() == "EXIT") { trayIcon.Visible = false; Application.Exit(); }
                    else if (path.ToUpper() != "CANCEL") {
                        try { Process.Start(new ProcessStartInfo(path) { UseShellExecute = true }); }
                        catch (Exception ex) { MessageBox.Show("Failed: " + ex.Message); }
                    }
                };
            }
            collection.Add(menuItem);
        }
    }

    [STAThread]
    static void Main() {
        Application.EnableVisualStyles();
        Application.Run(new QuickLaunchApp());
    }
}
