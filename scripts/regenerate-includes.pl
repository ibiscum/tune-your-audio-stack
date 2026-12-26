#!/usr/bin/env perl
use strict;
use warnings;

use Cwd qw(abs_path);
use File::Basename qw(dirname);
use File::Spec;
use Getopt::Long qw(GetOptions);
use IPC::Open3;
use Symbol qw(gensym);

sub usage {
    return <<'USAGE';
Usage: ./scripts/regenerate-includes.pl [--prefix <module-prefix>] [--repository <name>] [--branch <name> | --tag <name>] [ref]

Options:
  --prefix              Module path prefix used for external includes.
                        Examples: ibiscum, github.com/ibiscum, github.com/acme
                        Default: github.com/ibiscum
  --repository, --repo  Optional repository name filter.
                        Examples: snapcast, snapcast-rs, audiotools-rs
  --branch              Branch ref to resolve include modules from.
  --tag                 Tag ref to resolve include modules from.
  --help                Show this help text.

Environment:
  HUGO_MODULE_PREFIX      Default module prefix when --prefix is not set.
  HUGO_MODULE_REPOSITORY  Backward-compatible alias for HUGO_MODULE_PREFIX.
  HUGO_MODULE_REF         Default ref when no branch/tag/positional ref is set.
USAGE
}

sub require_command {
    my ($cmd) = @_;
    if (!defined $ENV{PATH} || $ENV{PATH} eq q{}) {
        die "PATH is not set; cannot find required command: $cmd\n";
    }

    for my $dir (split /:/, $ENV{PATH}) {
        my $candidate = File::Spec->catfile($dir, $cmd);
        if (-f $candidate && -x $candidate) {
            return;
        }
    }

    if ($cmd =~ m{/} && -f $cmd && -x $cmd) {
        return;
    }

    die "Missing required command: $cmd\n";
}

sub run_cmd {
    my (@cmd) = @_;
    system(@cmd);
    if (($? >> 8) != 0) {
        die "Command failed: @cmd\n";
    }
}

sub capture_cmd {
    my (@cmd) = @_;
    my $stderr = gensym;
    my $pid = open3(undef, my $out, $stderr, @cmd);
    my $stdout = do { local $/; <$out> // q{} };
    my $errout = do { local $/; <$stderr> // q{} };
    waitpid($pid, 0);
    if (($? >> 8) != 0) {
        die "Command failed: @cmd\n$errout";
    }
    return $stdout;
}

sub pin_module_version {
    my ($yaml_path, $module, $version) = @_;

    open my $in, '<', $yaml_path or die "Cannot read $yaml_path: $!\n";
    local $/;
    my $content = <$in>;
    close $in or die "Cannot close $yaml_path after read: $!\n";

    my $quoted_module = quotemeta($module);
    $content =~ s{(^\s*-\s+path:\s+$quoted_module\s*\n\s*version:\s*).*$}{$1$version}mg;

    open my $out, '>', $yaml_path or die "Cannot write $yaml_path: $!\n";
    print {$out} $content or die "Failed writing $yaml_path: $!\n";
    close $out or die "Cannot close $yaml_path after write: $!\n";
}

my $script_dir = abs_path(dirname(__FILE__));
my $root_dir = abs_path(File::Spec->catdir($script_dir, '..'));
chdir $root_dir or die "Failed to chdir to $root_dir: $!\n";

my $module_prefix = $ENV{HUGO_MODULE_PREFIX} // $ENV{HUGO_MODULE_REPOSITORY} // 'github.com/ibiscum';
my $repository_name;
my $branch;
my $tag;
my $help = 0;
GetOptions(
    'prefix=s'          => \$module_prefix,
    'repository|repo=s' => \$repository_name,
    'branch=s'          => \$branch,
    'tag=s'             => \$tag,
    'help'              => \$help,
) or die usage();

if ($help) {
    print usage();
    exit 0;
}

if (defined $branch && defined $tag) {
    die "Use either --branch or --tag, not both.\n";
}

if (@ARGV > 1) {
    die usage();
}

my $positional_ref = $ARGV[0];
my $ref = $tag // $branch // $ENV{HUGO_MODULE_REF} // $positional_ref;
my $resolved_prefix = $module_prefix;
$resolved_prefix =~ s{/$}{};
if ($resolved_prefix !~ m{/}) {
    $resolved_prefix = "github.com/$resolved_prefix";
}
if ($resolved_prefix eq q{}) {
    die "Module prefix cannot be empty.\n";
}
if (defined $repository_name && $repository_name eq q{}) {
    die "Repository name cannot be empty.\n";
}

my $yaml_path = File::Spec->catfile($root_dir, 'hugo.yaml');
my $gomod_path = File::Spec->catfile($root_dir, 'go.mod');

require_command('hugo');
require_command('go');
require_command('rg');

if (!-f $yaml_path) {
    die "hugo.yaml not found in $root_dir\n";
}
if (!-f $gomod_path) {
    die "go.mod not found in $root_dir\n";
}

open my $yaml_fh, '<', $yaml_path or die "Cannot read $yaml_path: $!\n";
my @yaml_lines = <$yaml_fh>;
close $yaml_fh or die "Cannot close $yaml_path after read: $!\n";

open my $gomod_fh, '<', $gomod_path or die "Cannot read $gomod_path: $!\n";
my @gomod_lines = <$gomod_fh>;
close $gomod_fh or die "Cannot close $gomod_path after read: $!\n";

my %seen_modules;
for my $line (@yaml_lines) {
    if ($line =~ /^\s*-\s+path:\s+([^\s#]+)/) {
        my $module = $1;
        $module =~ s/^["']//;
        $module =~ s/["']$//;
        next if index($module, "$resolved_prefix/") != 0;
        $seen_modules{$module} = 1;
    }
}

for my $line (@gomod_lines) {
    if ($line =~ /^\s*([^\s]+)\s+v[0-9][^\s]*(?:\s+\/\/.*)?$/) {
        my $module = $1;
        next if index($module, "$resolved_prefix/") != 0;
        $seen_modules{$module} = 1;
    }
}

my @modules = sort keys %seen_modules;
if (defined $repository_name) {
    my $target_module = "$resolved_prefix/$repository_name";
    @modules = grep { $_ eq $target_module } @modules;
}

if (!@modules) {
    if (defined $repository_name) {
        print "No matching module found for repository $repository_name under prefix $resolved_prefix in go.mod/hugo.yaml.\n";
    } else {
        print "No include modules found under prefix $resolved_prefix in go.mod/hugo.yaml.\n";
    }
    exit 0;
}

my $default_branch = 'develop';
my $ref_label = defined $tag ? 'tag' : defined $branch ? 'branch' : defined $ref ? 'ref' : 'auto';
my $repo_text = defined $repository_name ? ", repository: $repository_name" : q{};
if (defined $ref) {
    print "Updating include modules from prefix: $resolved_prefix$repo_text ($ref_label: $ref)\n";
} else {
    print "Updating include modules from prefix: $resolved_prefix$repo_text (auto: branch $default_branch, then pin resolved versions)\n";
}
for my $module (@modules) {
    system('rg', '-q', "path: $module", 'hugo.yaml');
    if (($? >> 8) != 0) {
        print "Skipping $module: no matching import in hugo.yaml\n";
        next;
    }

    my $module_ref = $ref;
    my $module_ref_label = $ref_label;
    if (!defined $module_ref) {
        $module_ref = $default_branch;
        $module_ref_label = 'branch';
        print "   using default branch $module_ref\n";
    }

    print "-> hugo mod get ${module}\@${module_ref} ($module_ref_label)\n";
    run_cmd('hugo', 'mod', 'get', "${module}\@${module_ref}");

    my $version = capture_cmd('go', 'list', '-m', '-f', '{{.Version}}', $module);
    chomp $version;
    pin_module_version($yaml_path, $module, $version);
    print "   pinned $module => $version\n";
}

print "Running hugo mod tidy...\n";
run_cmd('hugo', 'mod', 'tidy');

print "Building site to refresh rendered includes...\n";
run_cmd('hugo', '--gc', '--minify');

print "Done. Updated files:\n";
system(
    'git',
    '--no-pager',
    'status',
    '--short',
    '--',
    'hugo.yaml',
    'go.mod',
    'go.sum',
    'hugo.direct.sum',
    'public'
);
