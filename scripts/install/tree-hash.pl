use strict;
use warnings FATAL => 'all';
use Digest::SHA;
use File::Find;

chdir $ARGV[0] or die "chdir $ARGV[0]: $!";
my $tree = Digest::SHA->new(256);
find({ no_chdir => 1, preprocess => sub { sort @_ }, wanted => sub {
    my $path = $File::Find::name;
    return if $path eq '.';
    my @stat = lstat $path or die "lstat $path: $!";
    $tree->add($path, "\0", $stat[2], "\0");
    if (-l _) {
        my $target = readlink $path // die "readlink $path: $!";
        $tree->add($target, "\0");
    } elsif (-f _) {
        open my $file, '<:raw', $path or die "open $path: $!";
        $tree->add(Digest::SHA->new(256)->addfile($file)->digest);
        close $file or die "close $path: $!";
    } elsif (! -d _) {
        die "unsupported file type: $path";
    }
}}, '.');
print $tree->hexdigest, "\n";
