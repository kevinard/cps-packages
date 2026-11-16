/* SPDX-License-Identifier: MIT
 * Test fixture for the CPS worker's UID 1000, which has no /etc/passwd entry.
 * D-Bus initializes its user database even in its hash/string unit tests.
 * Preload only during tests; the library is never installed or packaged.
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <pwd.h>
#include <string.h>
#include <sys/types.h>

int getpwuid_r(uid_t uid, struct passwd *entry, char *buffer,
               size_t length, struct passwd **result)
{
    static const char fields[] = "builder\0x\0CPS build worker\0/build/home\0/bin/sh";
    char *cursor;

    if (uid != 1000) {
        int (*next)(uid_t, struct passwd *, char *, size_t, struct passwd **);
        next = dlsym(RTLD_NEXT, "getpwuid_r");
        if (!next) {
            *result = NULL;
            return ENOSYS;
        }
        return next(uid, entry, buffer, length, result);
    }
    *result = NULL;
    if (length < sizeof(fields))
        return ERANGE;
    memcpy(buffer, fields, sizeof(fields));
    cursor = buffer;
    entry->pw_name = cursor; cursor += sizeof("builder");
    entry->pw_passwd = cursor; cursor += sizeof("x");
    entry->pw_gecos = cursor; cursor += sizeof("CPS build worker");
    entry->pw_dir = cursor; cursor += sizeof("/build/home");
    entry->pw_shell = cursor;
    entry->pw_uid = uid;
    entry->pw_gid = 1000;
    *result = entry;
    return 0;
}
