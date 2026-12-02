# Compares a committed ruleset with the live one, as GitHub's REST API returns
# it.
#
# The committed file need only state what matters: the live ruleset may say
# more (server fields, defaults), but must agree with everything the committed
# file says. A key the committed file leaves out is not checked, so write
# `"exclude": []` or `"bypass_actors": []` where "none" matters. Arrays are
# sets: they must have the same size, with elements matched in any order.
#
# Usage: jq -n --argjson committed JSON --argjson live JSON -f compare.jq
#
# Outputs {committed, live, bypass_compared}, where `live` is the live ruleset
# cut down to the shape of `committed`; the two are equal exactly when the
# live ruleset agrees with the committed file.

def sorted: walk(if type == "array" then sort else . end);

# $l restricted, recursively, to what $c specifies. An element of an array in
# $l that agrees with an element of the matching array in $c becomes that
# element; other elements are kept whole, so they show up in a diff.
def project($c; $l):
  if ($c | type) == "object" and ($l | type) == "object" then
    $l | with_entries(
      select(.key as $k | $c | has($k))
      | .value = project($c[.key]; .value))
  elif ($c | type) == "array" and ($l | type) == "array" then
    [$l[] as $y | first(($c[] | select(project(.; $y) == .)), $y)] | sort
  else
    $l
  end;

($live | sorted) as $l
# GitHub only shows bypass_actors to tokens with write access to the ruleset
| ($l | has("bypass_actors")) as $bypass_compared
| ($committed | sorted | if $bypass_compared then . else del(.bypass_actors) end) as $c
| {committed: $c, live: project($c; $l), $bypass_compared}
