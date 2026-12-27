/* drdoom: PROVEN: equal to the machine code on every input, under drdoom's stated assumptions; certificate cJSON_DetachItemViaPointer.smt2. cJSON_DetachItemViaPointer recovered from cJSON_DetachItemViaPointer @ 0x203eb0. */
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

CJSON_PUBLIC(cJSON *) cJSON_DetachItemViaPointer(cJSON *parent, cJSON * const item)
{
    if ((parent == NULL) || (item == NULL))
    {
        return NULL;
    }

    if (item != parent->child)
    {
        /* not the first element */
        item->prev->next = item->next;
    }
    if (item->next != NULL)
    {
        /* not the last element */
        item->next->prev = item->prev;
    }

    if (item == parent->child)
    {
        /* first element */
        parent->child = item->next;
    }
    else if (item->next == NULL)
    {
        /* last element */
        parent->child->prev = item->prev;
    }

    /* make sure the detached item doesn't point anywhere anymore */
    item->prev = NULL;
    item->next = NULL;

    return item;
}
