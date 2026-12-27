/* drdoom: COUNTEREXAMPLE: an attempt, not a result: it differs from the machine code. cJSON_SetValuestring recovered from cJSON_SetValuestring @ 0x201c90. */
/* The declarations this function needs, from cJSON.h and cJSON.c (MIT licence). */
#include <stddef.h>

#define CJSON_PUBLIC(type) type
#define CJSON_CDECL
#define INT_MAX 2147483647
#define INT_MIN (-INT_MAX - 1)
#define cJSON_String (1 << 4)
#define cJSON_IsReference 256

typedef int cJSON_bool;

typedef struct cJSON
{
    struct cJSON *next;
    struct cJSON *prev;
    struct cJSON *child;
    int type;
    char *valuestring;
    int valueint;
    double valuedouble;
    char *string;
} cJSON;
_Static_assert(offsetof(struct cJSON, next) == 0, "next");
_Static_assert(offsetof(struct cJSON, prev) == 8, "prev");
_Static_assert(offsetof(struct cJSON, child) == 16, "child");
_Static_assert(offsetof(struct cJSON, type) == 24, "type");
_Static_assert(offsetof(struct cJSON, valuestring) == 32, "valuestring");
_Static_assert(offsetof(struct cJSON, valueint) == 40, "valueint");
_Static_assert(offsetof(struct cJSON, valuedouble) == 48, "valuedouble");
_Static_assert(offsetof(struct cJSON, string) == 56, "string");

/* static in cJSON.c: the C reads the original's copy, at its address */
typedef struct internal_hooks
{
    void *(CJSON_CDECL *allocate)(size_t size);
    void (CJSON_CDECL *deallocate)(void *pointer);
    void *(CJSON_CDECL *reallocate)(void *pointer, size_t size);
} internal_hooks;
_Static_assert(offsetof(struct internal_hooks, allocate) == 0, "allocate");
_Static_assert(offsetof(struct internal_hooks, deallocate) == 8, "deallocate");
_Static_assert(offsetof(struct internal_hooks, reallocate) == 16, "reallocate");
extern internal_hooks global_hooks;

size_t strlen(const char *s);
char *strcpy(char *dst, const char *src);
void *memcpy(void *dst, const void *src, size_t n);

/* cJSON_strdup(string, hooks) from cJSON.c, as a macro (a GNU statement expression) */
#define cJSON_strdup(string, hooks) ({ \
    const unsigned char *strdup_string = (string); \
    unsigned char *strdup_copy = NULL; \
    if (strdup_string != NULL) \
    { \
        size_t strdup_length = strlen((const char*)strdup_string) + sizeof(""); \
        strdup_copy = (unsigned char*)(hooks)->allocate(strdup_length); \
        if (strdup_copy != NULL) \
        { \
            memcpy(strdup_copy, strdup_string, strdup_length); \
        } \
    } \
    strdup_copy; })

/* cJSON_free(object) from cJSON.c, as a macro */
#define cJSON_free(object) (global_hooks.deallocate(object))

CJSON_PUBLIC(char*) cJSON_SetValuestring(cJSON *object, const char *valuestring)
{
    char *copy = NULL;
    /* if object's type is not cJSON_String or is cJSON_IsReference, it should not set valuestring */
    if ((object == NULL) || !(object->type & cJSON_String) || (object->type & cJSON_IsReference))
    {
        return NULL;
    }
    /* return NULL if the object is corrupted */
    if (object->valuestring == NULL)
    {
        return NULL;
    }
    if (strlen(valuestring) <= strlen(object->valuestring))
    {
        strcpy(object->valuestring, valuestring);
        return object->valuestring;
    }
    copy = (char*) cJSON_strdup((const unsigned char*)valuestring, &global_hooks);
    if (copy == NULL)
    {
        return NULL;
    }
    if (object->valuestring != NULL)
    {
        cJSON_free(object->valuestring);
    }
    object->valuestring = copy;

    return copy;
}
