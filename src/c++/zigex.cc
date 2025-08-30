#include "../c/zigex.h"
#include <regex>

void zigex_match(const char* target, const char* pattern, Match** matches, size_t* match_count)
{
    std::regex re(pattern);
    std::cmatch cmatches;
    std::regex_match(target, cmatches, re);

    *match_count = cmatches.size();

    *matches = static_cast<Match*>(malloc(sizeof(Match) * (*match_count)));

    // copy data
    for (size_t i = 0; i < *match_count; ++i) {
        (*matches)[i].ptr = cmatches[i].first;
        (*matches)[i].len = cmatches[i].length();
    }
}

void zigex_free(Match *match)
{
    if (match) {
        free(match);
    }
}
