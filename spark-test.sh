#!/usr/bin/env roundup

describe "spark: Generates sparklines for a set of data."

spark="./spark"

it_shows_help_with_no_argv() {
  $spark | grep USAGE
}

it_graphs_argv_data() {
  graph="$($spark 1,5,22,13,5)"

  test $graph = '▁▂█▅▂'
}

it_charts_pipe_data() {
  data="0,30,55,80,33,150"
  graph="$(echo $data | $spark)"

  test $graph = '▁▂▃▄▂█'
}

it_charts_spaced_data() {
  data="0 30 55 80 33 150"
  graph="$($spark $data)"

  test $graph = '▁▂▃▄▂█'
}

it_charts_way_spaced_data() {
  data="0 30               55 80 33     150"
  graph="$($spark $data)"

  test $graph = '▁▂▃▄▂█'
}

it_handles_decimals() {
  data="5.5,20"
  graph="$($spark $data)"

  test $graph = '▁█'
}

it_charts_100_lt_300() {
  data="1,2,3,4,100,5,10,20,50,300"
  graph="$($spark $data)"

  test $graph = '▁▁▁▁▃▁▁▁▂█'
}

it_charts_50_lt_100() {
  data="1,50,100"
  graph="$($spark $data)"

  test $graph = '▁▄█'
}

it_charts_4_lt_8() {
  data="2,4,8"
  graph="$($spark $data)"

  test $graph = '▁▃█'
}

it_charts_no_tier_0() {
  data="1,2,3,4,5"
  graph="$($spark $data)"

  test $graph = '▁▂▄▆█'
}

it_equalizes_at_midtier_on_same_data() {
  data="1,1,1,1"
  graph="$($spark $data)"

  test $graph = '▅▅▅▅'
}

it_scales_negative_values_to_the_observed_range() {
  test "$("$spark" -20 -10 -5)" = '▁▅█'
}

it_preserves_mixed_sign_scaling() {
  test "$("$spark" 5 0 10 -20)" = '▆▅█▁'
}

it_centers_constant_negative_values() {
  test "$("$spark" -5 -5 -5)" = '▅▅▅'
}

it_scales_values_above_the_32_bit_range() {
  test "$("$spark" 4294967296 4294967297)" = '▁█'
}

it_rejects_non_numeric_data() {
  bin="$PWD/${spark#./}"
  dir="$(mktemp -d)"
  # run where a relative, dot-free path works: spark strips text after a "."
  if (cd "$dir" && echo '4 a[$(touch>pwned)] 2' | "$bin" 2>/dev/null); then
    rm -rf "$dir"; return 1
  fi
  if test -e "$dir/pwned"; then
    rm -rf "$dir"; return 1
  fi
  rm -rf "$dir"
}
