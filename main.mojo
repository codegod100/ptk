from sys import ffi
from sys.ffi import external_call

alias gtk_get_major_version_t = fn() -> Int32
alias gtk_init_check_t = fn(argc: UInt64, argv: UInt64) -> Int32
alias gtk_window_new_t = fn(window_type: Int32) -> UInt64
alias gtk_widget_show_t = fn(widget: UInt64) -> NoneType
alias gtk_main_t = fn() -> NoneType

alias gtk_window_set_title_t = fn(window: UInt64, title: UInt64) -> NoneType
alias gtk_window_set_default_size_t = fn(window: UInt64, width: Int32, height: Int32) -> NoneType
alias gtk_label_new_t = fn(text: UInt64) -> UInt64
alias gtk_container_add_t = fn(container: UInt64, widget: UInt64) -> NoneType
alias gtk_widget_show_all_t = fn(widget: UInt64) -> NoneType
alias g_get_prgname_t = fn() -> UInt64

# GCallback is any function pointer; we use gtk_main_quit directly.
alias g_signal_connect_data_t = fn(instance: UInt64, detailed_signal: Pointer[Int8], c_handler: gtk_main_t, data: UInt64, destroy_data: UInt64, connect_flags: UInt32) -> UInt64

# Optional helper functions from build/libptkhelper.so if available
alias ptk_set_title_t = fn(window: UInt64) -> NoneType
alias ptk_make_label_t = fn() -> UInt64
alias ptk_connect_destroy_t = fn(widget: UInt64) -> NoneType

def main():
    var handle = ffi.DLHandle("libgtk-3.so.0")

    # Probe GTK version
    var get_major = handle.get_function[gtk_get_major_version_t]("gtk_get_major_version")
    var major = get_major()
    print("GTK major:", major)

    # Initialize GTK (headless-safe)
    var init_check = handle.get_function[gtk_init_check_t]("gtk_init_check")
    var ok = init_check(0, 0)
    if ok == 0:
        print("GTK init_check failed (likely no DISPLAY)")
        return

    # Resolve functions
    var window_new = handle.get_function[gtk_window_new_t]("gtk_window_new")
    var widget_show = handle.get_function[gtk_widget_show_t]("gtk_widget_show")
    var gtk_main = handle.get_function[gtk_main_t]("gtk_main")
    var gtk_main_quit = handle.get_function[gtk_main_t]("gtk_main_quit")
    var set_title = handle.get_function[gtk_window_set_title_t]("gtk_window_set_title")
    var set_default_size = handle.get_function[gtk_window_set_default_size_t]("gtk_window_set_default_size")
    var label_new = handle.get_function[gtk_label_new_t]("gtk_label_new")
    var container_add = handle.get_function[gtk_container_add_t]("gtk_container_add")
    var signal_connect_data = handle.get_function[g_signal_connect_data_t]("g_signal_connect_data")
    var widget_show_all = handle.get_function[gtk_widget_show_all_t]("gtk_widget_show_all")

    # Create window
    var window = window_new(0)  # GTK_WINDOW_TOPLEVEL = 0

    # Set size and use program name as title
    set_default_size(window, 480, 320)
    var g_get_prgname = handle.get_function[g_get_prgname_t]("g_get_prgname")
    var pname = g_get_prgname()
    if pname != 0:
        set_title(window, pname)

    # Try helper for better title/label and close wiring (if present)
    var hlp = ffi.DLHandle("./build/libptkhelper.so")
    if hlp.handle:
        var ptk_set_title = hlp.get_function[ptk_set_title_t]("ptk_set_title")
        var ptk_make_label = hlp.get_function[ptk_make_label_t]("ptk_make_label")
        var ptk_connect_destroy = hlp.get_function[ptk_connect_destroy_t]("ptk_connect_destroy")
        ptk_set_title(window)
        var label2 = ptk_make_label()
        container_add(window, label2)
        ptk_connect_destroy(window)
    else:
        # Fallback label (reuse program name as text)
        var label = label_new(pname)
        container_add(window, label)

    # (Optional) helper wiring is available via c/ptk_helper.c once built.

    # Note: close handling via signal requires C strings; relying on timeout below.

    # Auto-quit after N seconds to avoid long-lived window
    # external_call["alarm", UInt32, UInt32](5)

    widget_show_all(window)
    gtk_main()
