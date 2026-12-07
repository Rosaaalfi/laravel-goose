#include "goose.h"
#include "argon2_config.h"
#include "argon2.h"

#ifdef _WIN32
#include <windows.h>
#include <bcrypt.h>
#elif defined(__linux__)
#include <errno.h>
#include <sys/random.h>
#endif

#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>

typedef struct { uint8_t *data; int64_t len; } sl_u8;

static void wipe(void *memory, size_t length) {
    volatile uint8_t *p = (volatile uint8_t *)memory;
    while (length-- > 0) { *p++ = 0; }
}

static int fill_random(uint8_t *out, size_t length) {
#ifdef _WIN32
    return BCryptGenRandom(NULL, out, (ULONG)length, BCRYPT_USE_SYSTEM_PREFERRED_RNG) == 0;
#elif defined(__linux__)
    size_t done = 0;
    while (done < length) {
        ssize_t result = getrandom(out + done, length - done, 0);
        if (result < 0 && errno == EINTR) { continue; }
        if (result <= 0) { return 0; }
        done += (size_t)result;
    }
    return 1;
#else
    (void)out;
    (void)length;
    return 0;
#endif
}

int32_t pw_hash(sl_u8 pw, gs_rref out) {
    uint8_t password[PW_MAX_PASSWORD_LEN];
    uint8_t salt[PW_ARGON2_SALT_LEN];
    char encoded[PW_MAX_ENCODED_LEN] = {0};
    int32_t result = -4;
    if (pw.len < 0 || (pw.len > 0 && pw.data == NULL)) { return -2; }
    if (pw.len > PW_MAX_PASSWORD_LEN) { return -1; }
    if (pw.len > 0) { memcpy(password, pw.data, (size_t)pw.len); }
    if (!fill_random(salt, sizeof(salt))) {
        wipe(password, sizeof(password));
        wipe(salt, sizeof(salt));
        return -3;
    }
    int rc = argon2id_hash_encoded(
        PW_ARGON2_TIME_COST,
        PW_ARGON2_MEMORY_KIB,
        PW_ARGON2_PARALLELISM,
        password,
        (size_t)pw.len,
        salt,
        sizeof(salt),
        PW_ARGON2_HASH_LEN,
        encoded,
        sizeof(encoded));
    if (rc == ARGON2_OK) {
        size_t length = strlen(encoded);
        gs_bld_append(out, encoded, (int64_t)length);
        result = (int32_t)length;
    }
    wipe(password, sizeof(password));
    wipe(salt, sizeof(salt));
    wipe(encoded, sizeof(encoded));
    return result;
}

static int copy_encoded(sl_u8 encoded, char *out, size_t capacity) {
    if (encoded.len <= 0 || encoded.len >= (int64_t)capacity || encoded.data == NULL) {
        return 0;
    }
    if (memchr(encoded.data, '\0', (size_t)encoded.len) != NULL) { return 0; }
    memcpy(out, encoded.data, (size_t)encoded.len);
    out[encoded.len] = '\0';
    return 1;
}

int32_t pw_verify(sl_u8 encoded, sl_u8 pw) {
    char text[PW_MAX_ENCODED_LEN];
    uint8_t password[PW_MAX_PASSWORD_LEN];
    int32_t valid = 0;
    if (pw.len < 0 || pw.len > PW_MAX_PASSWORD_LEN || (pw.len > 0 && pw.data == NULL)) {
        return 0;
    }
    if (!copy_encoded(encoded, text, sizeof(text))) { return 0; }
    if (pw.len > 0) { memcpy(password, pw.data, (size_t)pw.len); }
    valid = argon2id_verify(text, password, (size_t)pw.len) == ARGON2_OK;
    wipe(password, sizeof(password));
    wipe(text, sizeof(text));
    return valid;
}

int32_t pw_needs_rehash(sl_u8 encoded) {
    char text[PW_MAX_ENCODED_LEN];
    char prefix[96];
    int prefix_len = snprintf(
        prefix,
        sizeof(prefix),
        "$argon2id$v=19$m=%u,t=%u,p=%u$",
        (unsigned)PW_ARGON2_MEMORY_KIB,
        (unsigned)PW_ARGON2_TIME_COST,
        (unsigned)PW_ARGON2_PARALLELISM);
    if (prefix_len < 0 || (size_t)prefix_len >= sizeof(prefix)) { return 1; }
    if (!copy_encoded(encoded, text, sizeof(text))) { return 1; }
    int needs_rehash = encoded.len < prefix_len || memcmp(text, prefix, (size_t)prefix_len) != 0;
    if (!needs_rehash) {
        char *salt_end = strchr(text + prefix_len, '$');
        if (salt_end == NULL || salt_end == text + prefix_len ||
            salt_end[1] == '\0' || strchr(salt_end + 1, '$') != NULL) {
            needs_rehash = 1;
        }
    }
    wipe(text, sizeof(text));
    wipe(prefix, sizeof(prefix));
    return needs_rehash;
}

int32_t pw_random(gs_rref out, int64_t length) {
    uint8_t bytes[PW_MAX_RANDOM_BYTES];
    if (length < 0 || length > PW_MAX_RANDOM_BYTES) { return -1; }
    if (!fill_random(bytes, (size_t)length)) {
        wipe(bytes, sizeof(bytes));
        return -2;
    }
    if (length > 0) { gs_bld_append(out, bytes, length); }
    wipe(bytes, sizeof(bytes));
    return 1;
}

int32_t pw_official_kat(void) {
    uint8_t password[32], salt[16], secret[8], ad[12], output[32];
    static const uint8_t expected[32] = {
        0x0d, 0x64, 0x0d, 0xf5, 0x8d, 0x78, 0x76, 0x6c,
        0x08, 0xc0, 0x37, 0xa3, 0x4a, 0x8b, 0x53, 0xc9,
        0xd0, 0x1e, 0xf0, 0x45, 0x2d, 0x75, 0xb6, 0x5e,
        0xb5, 0x25, 0x20, 0xe9, 0x6b, 0x01, 0xe6, 0x59
    };
    argon2_context context;
    memset(password, 1, sizeof(password));
    memset(salt, 2, sizeof(salt));
    memset(secret, 3, sizeof(secret));
    memset(ad, 4, sizeof(ad));
    memset(output, 0, sizeof(output));
    memset(&context, 0, sizeof(context));
    context.out = output;
    context.outlen = sizeof(output);
    context.pwd = password;
    context.pwdlen = sizeof(password);
    context.salt = salt;
    context.saltlen = sizeof(salt);
    context.secret = secret;
    context.secretlen = sizeof(secret);
    context.ad = ad;
    context.adlen = sizeof(ad);
    context.t_cost = 3;
    context.m_cost = 32;
    context.lanes = 4;
    context.threads = 4;
    context.version = ARGON2_VERSION_13;
    int passed = argon2id_ctx(&context) == ARGON2_OK &&
        memcmp(output, expected, sizeof(expected)) == 0;
    wipe(password, sizeof(password));
    wipe(salt, sizeof(salt));
    wipe(secret, sizeof(secret));
    wipe(ad, sizeof(ad));
    wipe(output, sizeof(output));
    wipe(&context, sizeof(context));
    return passed;
}
