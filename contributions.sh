#!/usr/bin/env bash

# adding count lines command alias
git config --global alias.count-lines "! git log --author=\"\$1\" --pretty=tformat: --numstat | awk '{ add += \$1; subs += \$2; loc += \$1 - \$2 } END { printf \"added lines: %s, removed lines: %s, total lines: %s\n\", add, subs, loc }' #"

# list of unique authors
authors=$(git log -s --format='%ae' | sort -u)

declare -A result # map <author, count-lines output>
declare -A lines  # map <author, tot changed lines>
tot=0 #tot lines changed in the project
for author in $authors; do # loop over authors
	cnt="$(git count-lines "$author";)" # get count-lines output
	t="${cnt##*total lines: }" # get tot changed lines for each authors from count-lines output
	if [ "$t" != "" ]
	then
		tot="$((tot + t))" # update overall total
		lines["$author"]="$t" # keep line count for sorting
		result["$author"]="$({ echo "$author => "; echo "$cnt"; } | tr "\n" " ")" # put value in the map
	fi
done

# authors sorted by lines changed desc (print "<lines>\t<author>", sort, drop count)
authors_sorted=$(for author in "${!lines[@]}"; do printf '%s\t%s\n' "${lines[$author]}" "$author"; done | sort -rn | cut -f2-)
while IFS= read -r author; do # iterate authors in sorted order
	[ -z "$author" ] && continue
	# compute percentage of contributions
	perc="$( awk -v var1="${lines[$author]}" -v var2="$tot" 'BEGIN { print  ( var1 / var2 * 100) }')"
    echo "${result[$author]}($perc%)" # output that value to console
done <<< "$authors_sorted"