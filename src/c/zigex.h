#ifndef _ZIGEX_H_
#define _ZIGEX_H_

#ifdef __cplusplus

#include <cstddef>

extern "C" {

#else

#include <stddef.h>

#endif


typedef struct Match {

    const char* ptr;
    size_t      len;

} Match;


// Match on the provided target with the provided pattern
// Results are stored in "matches" and the number of matches in "match_count"
// Caller owns "matches" and should free them when done
void zigex_match(const char* target, const char* pattern, Match** matches, size_t* match_count);


// Frees the allocated matched data
void zigex_free(Match* match);


#ifdef __cplusplus
}
#endif

#endif
