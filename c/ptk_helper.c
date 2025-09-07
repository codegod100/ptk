#include <gtk/gtk.h>

// Set a default window title
void ptk_set_title(GtkWidget *window) {
    gtk_window_set_title(GTK_WINDOW(window), "PTK Mojo/GTK");
}

// Create a label with default text
GtkWidget* ptk_make_label(void) {
    return gtk_label_new("Hello from Mojo");
}

// Connect destroy signal to gtk_main_quit
void ptk_connect_destroy(GtkWidget *widget) {
    g_signal_connect(widget, "destroy", G_CALLBACK(gtk_main_quit), NULL);
}

