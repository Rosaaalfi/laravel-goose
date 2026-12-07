#include "goose.h"
#include "argon2.h"

#ifdef _WIN32
#include <windows.h>
#include <bcrypt.h>
#endif

#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>

typedef struct { uint8_t *data; int64_t len; } sl_u8;

int32_t pw_random(gs_rref out) {
#ifdef _WIN32
    uint8_t salt[16];
    if (BCryptGenRandom(NULL, salt, sizeof(salt), BCRYPT_USE_SYSTEM_PREFERRED_RNG) != 0) {
        return -1;
    }
    gs_bld_append(out, salt, sizeof(salt));
    return 16;
#else
    return -1;
#endif
}

int32_t pw_hash(sl_u8 pw, gs_rref out) {
    uint8_t salt[16];
#ifdef _WIN32
    if (BCryptGenRandom(NULL, salt, sizeof(salt), BCRYPT_USE_SYSTEM_PREFERRED_RNG) != 0) {
        return -1;
    }
#else
    return -2;
#endif
    char encoded[512];
    int rc = argon2id_hash_encoded(
        2,
        19456,
        1,
        pw.data,
        (size_t)pw.len,
        salt,
        sizeof(salt),
        32,
        encoded,
        sizeof(encoded));
    if (rc != ARGON2_OK) {
        return -100 - rc;
    }
    gs_bld_append(out, encoded, (int64_t)strlen(encoded));
    return (int32_t)strlen(encoded);
}

int32_t pw_verify(sl_u8 encoded, sl_u8 pw) {
    char text[1025];
    if (encoded.len < 0 || encoded.len >= (int64_t)sizeof(text)) {
        return -1;
    }
    memcpy(text, encoded.data, (size_t)encoded.len);
    text[encoded.len] = '\0';
    return argon2id_verify(text, pw.data, (size_t)pw.len);
}
