/* libc.h: stands in for the C library when examples/patchdiff builds cJSON (cjson.py puts it in place of
 * cJSON.c's #include <string.h>, <stdio.h>, <math.h>, <stdlib.h>, <ctype.h>, <limits.h> and <float.h>; the
 * last two, which need no C library, it includes itself).
 *
 * The x86-64 build is a Linux program, and this Mac has no Linux C library to link it with, so both builds
 * get the same small stand-in: the declarations cJSON.c needs, and placeholder definitions so that the
 * link succeeds. They are not a usable C library (malloc returns NULL). DrDoom doesn't look inside called
 * functions: it checks that both sides make the same calls with the same arguments, and treats what a call
 * returns as unknown. Only demo.py's native run on arm64 runs any of them (strlen and strcpy, written to do
 * what the real ones do).
 *
 * The placeholders are weak, so that clang can't learn anything from their bodies when it optimizes
 * cJSON's code (a call to one compiles as a call to an unknown function), and hidden, so that each build
 * calls its own copy directly.
 */
#include <stddef.h>
#include <limits.h>
#include <float.h>

size_t strlen(const char *s);
char *strcpy(char *dst, const char *src);
int strcmp(const char *a, const char *b);
int strncmp(const char *a, const char *b, size_t n);
void *memcpy(void *dst, const void *src, size_t n);
void *memset(void *dst, int c, size_t n);
int sprintf(char *dst, const char *format, ...);
int sscanf(const char *src, const char *format, ...);
double strtod(const char *src, char **end);
double fabs(double x);
int tolower(int c);
void *malloc(size_t size);
void free(void *pointer);
void *realloc(void *pointer, size_t size);

#define PLACEHOLDER __attribute__((weak, visibility("hidden"), noinline))

PLACEHOLDER size_t strlen(const char *s) { size_t n = 0; while (s[n]) n++; return n; }
PLACEHOLDER char *strcpy(char *dst, const char *src) { char *d = dst; while ((*d++ = *src++)) {} return dst; }
PLACEHOLDER int strcmp(const char *a, const char *b) { while (*a && *a == *b) { a++; b++; } return (unsigned char)*a - (unsigned char)*b; }
PLACEHOLDER int strncmp(const char *a, const char *b, size_t n) { for (; n && *a && *a == *b; n--) { a++; b++; } return n ? (unsigned char)*a - (unsigned char)*b : 0; }
PLACEHOLDER void *memcpy(void *dst, const void *src, size_t n) { char *d = dst; const char *s = src; while (n--) *d++ = *s++; return dst; }
PLACEHOLDER void *memset(void *dst, int c, size_t n) { char *d = dst; while (n--) *d++ = (char)c; return dst; }
PLACEHOLDER int sprintf(char *dst, const char *format, ...) { (void)format; dst[0] = 0; return 0; }
PLACEHOLDER int sscanf(const char *src, const char *format, ...) { (void)src; (void)format; return 0; }
PLACEHOLDER double strtod(const char *src, char **end) { if (end) *end = (char *)src; return 0; }
PLACEHOLDER double fabs(double x) { return x < 0 ? -x : x; }
PLACEHOLDER int tolower(int c) { return c >= 'A' && c <= 'Z' ? c + 32 : c; }
PLACEHOLDER void *malloc(size_t size) { (void)size; return NULL; }
PLACEHOLDER void free(void *pointer) { (void)pointer; }
PLACEHOLDER void *realloc(void *pointer, size_t size) { (void)pointer; (void)size; return NULL; }
