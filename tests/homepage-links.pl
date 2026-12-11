use strict;
use warnings;
use File::Temp qw(tempdir);
use Test::More;

my @pages = qw(
    raspberry-pi-boot-troubleshooting
    no-realtime-clock
    snapcast-fork
    shairport-sync
    applications
);

for my $prefix ('', '/tune-your-audio-stack') {
    my $output = tempdir(CLEANUP => 1);
    my $base_url = "https://example.org$prefix/";
    my $status = system('hugo', '--quiet', '--minify', '--baseURL', $base_url, '--destination', $output);
    is($status, 0, "build succeeds with base URL $base_url") or BAIL_OUT('Hugo build failed');

    open my $index, '<', "$output/index.html" or die "Cannot open generated index: $!";
    local $/;
    my $html = <$index>;
    for my $page (@pages) {
        like(
            $html,
            qr{<a href=\Q$prefix/docs/$page\E(?:\s|>)},
            "feature card points to $prefix/docs/$page"
        );
        ok(-f "$output/docs/$page/index.html", "destination $page exists");
    }
}

done_testing();
