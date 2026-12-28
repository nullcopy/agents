#!/bin/sh
set -eu

if ! state_dir=$(opencode debug paths state 2>/dev/null) || [ -z "$state_dir" ]; then
  printf 'OpenCode favorites unavailable: could not locate the state directory.\n' >&2
  exit 1
fi
if ! perl -MJSON::PP -e 1 >/dev/null 2>&1; then
  printf 'OpenCode favorites unavailable: Perl with JSON::PP is required.\n' >&2
  exit 1
fi

exec perl -MJSON::PP - "$state_dir/model.json" <<'PERL'
use strict;
use warnings;

sub unavailable {
  print STDERR "OpenCode favorites unavailable: $_[0]\n";
  exit 1;
}

open my $file, '<:raw', $ARGV[0] or unavailable('model.json is missing or unreadable.');
local $/;
my $contents = <$file>;
my $state = eval { decode_json($contents // '') };
ref($state) eq 'HASH' && ref($state->{favorite}) eq 'ARRAY'
  or unavailable('model.json does not contain a valid favorite array.');

binmode STDOUT, ':encoding(UTF-8)';
my %seen;
for my $entry (@{$state->{favorite}}) {
  next unless ref($entry) eq 'HASH';
  my ($provider, $model) = @{$entry}{qw(providerID modelID)};
  next unless defined($provider) && encode_json($provider) =~ /^"/ && $provider =~ m{\A[^/#\p{Space}\p{Cc}]+\z};
  next unless defined($model) && encode_json($model) =~ /^"/ && $model =~ /\A[^#\p{Space}\p{Cc}]+\z/;
  my $id = "$provider/$model";
  print "$id\n" unless $seen{$id}++;
}
PERL
