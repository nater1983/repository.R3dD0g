#include <dbus/dbus.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>

static void get_prop(DBusConnection *conn, const char *prop, char *buf, size_t len) {
    DBusMessage *msg, *reply;
    DBusMessageIter args, variant;
    const char *iface = "org.freedesktop.locale1";
    const char *val = "";

    buf[0] = '\0';
    msg = dbus_message_new_method_call("org.freedesktop.locale1",
        "/org/freedesktop/locale1", "org.freedesktop.DBus.Properties", "Get");
    if (!msg) return;

    dbus_message_append_args(msg, DBUS_TYPE_STRING, &iface,
        DBUS_TYPE_STRING, &prop, DBUS_TYPE_INVALID);
    reply = dbus_connection_send_with_reply_and_block(conn, msg, 1000, NULL);
    dbus_message_unref(msg);
    if (!reply) return;

    if (dbus_message_iter_init(reply, &args) &&
        dbus_message_iter_get_arg_type(&args) == DBUS_TYPE_VARIANT) {
        dbus_message_iter_recurse(&args, &variant);
        if (dbus_message_iter_get_arg_type(&variant) == DBUS_TYPE_STRING) {
            dbus_message_iter_get_basic(&variant, &val);
            snprintf(buf, len, "%s", val);
        }
    }
    dbus_message_unref(reply);
}

static void apply_keymap(DBusConnection *conn) {
    char layout[128], model[128], variant[128], options[256];
    char *argv[12];
    int i = 0;

    get_prop(conn, "X11Layout", layout, sizeof(layout));
    if (!layout[0]) return;

    get_prop(conn, "X11Model", model, sizeof(model));
    get_prop(conn, "X11Variant", variant, sizeof(variant));
    get_prop(conn, "X11Options", options, sizeof(options));

    argv[i++] = "setxkbmap";
    if (model[0])   { argv[i++] = "-model";   argv[i++] = model; }
    argv[i++] = "-layout"; argv[i++] = layout;
    if (variant[0]) { argv[i++] = "-variant"; argv[i++] = variant; }
    if (options[0]) { argv[i++] = "-option";  argv[i++] = options; }
    argv[i] = NULL;

    if (fork() == 0) {
        execvp("setxkbmap", argv);
        _exit(1);
    }
    wait(NULL);
}

int main(void) {
    DBusError err;
    DBusConnection *conn;

    dbus_error_init(&err);
    conn = dbus_bus_get(DBUS_BUS_SYSTEM, &err);
    if (!conn) return 1;

    apply_keymap(conn);

    dbus_bus_add_match(conn,
        "type='signal',interface='org.freedesktop.DBus.Properties',"
        "member='PropertiesChanged',path='/org/freedesktop/locale1'", &err);
    dbus_connection_flush(conn);

    while (dbus_connection_read_write_dispatch(conn, -1)) {
        DBusMessage *msg = dbus_connection_pop_message(conn);
        if (!msg) continue;
        if (dbus_message_is_signal(msg, "org.freedesktop.DBus.Properties", "PropertiesChanged"))
            apply_keymap(conn);
        dbus_message_unref(msg);
    }
    return 0;
}
