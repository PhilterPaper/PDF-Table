use strict;
use warnings;
use Cwd;
use File::Slurp;
use File::Copy qw(copy);

my $cur_dir = getcwd();
my ($project, $full_proj, $base_dir, $extra_dir);
if      ($cur_dir =~ m/^(.*\/PDF-Builder)(.*)/) {
    $project = 'pdfbuilder';
    $full_proj = 'PDF::Builder';
    $base_dir = $1;
    $extra_dir = $2;
} elsif ($cur_dir =~ m/^(.*\/PDF-Table)(.*)/) {
    $project = 'pdftable';
    $full_proj = 'PDF::Table';
    $base_dir = $1;
    $extra_dir = $2;
} elsif ($cur_dir =~ m/^(.*\/Text-KnuthPlass)(.*)/) {
    $project = 'textknuthplass';
    $full_proj = 'Text::KnuthPlass';
    $base_dir = $1;
    $extra_dir = $2;
} else {
    die "Not in a supported directory or project";
}

my $proj_dir = $base_dir;
$proj_dir =~ s#/[^/]*$#/proj_docs#;
$proj_dir = "$proj_dir/$project";
my ($mtime_new, $mtime_old);
my ($in_txt, $out_txt, @OUTPUT, $OUT, $output);

# first, handle RoadMap.md
# if this version at INFO/RoadMap.md younger than copy in proj_dir
$mtime_new = (stat("$base_dir/INFO/RoadMap.md"))[9];
$mtime_old = (stat("$proj_dir/docs/RoadMap.md"))[9];
if ($mtime_new > $mtime_old) {
    print "Updating RoadMap.*\n";
    # make into HTML, update and move to proj_dirs
    system("md2html $base_dir/INFO/RoadMap");
    # RoadMap.html is in INFO directory, needs updating
    $in_txt = read_file("$base_dir/INFO/RoadMap.html");
    $output = "$base_dir/RoadMap.rev.html";

    $in_txt =~ s#$base_dir/INFO/RoadMap Markdown#RoadMap for $full_proj#;
    $in_txt =~ s#</title>#</title>\n<link rel="stylesheet" href="../../resources/common.css">#;
    $in_txt =~ s#body \{ font-size: 12pt; \}\n##;
    open($OUT, '>', $output) or die "unable to open output file $output";
    my @OUTPUT = split /\n/,$in_txt;
    while (@OUTPUT) {
	my $line = shift @OUTPUT;
	print $OUT "$line\n";
    }
    close($OUT);

    copy("$base_dir/RoadMap.rev.html", "$proj_dir/docs/RoadMap.html");
    unlink("$base_dir/RoadMap.rev.html");
    unlink("$base_dir/INFO/RoadMap.html");
    
    # copy new RoadMap to proj_dirs, overwriting existing
    copy("$base_dir/INFO/RoadMap.md", "$proj_dir/docs/RoadMap.md");
} # end of updating RoadMap files

# second, handle README.md
# if this version at ./README.md younger than copy in proj_dir
$mtime_new = (stat("$base_dir/README.md"))[9];
$mtime_old = (stat("$proj_dir/docs/README.md"))[9];
if ($mtime_new > $mtime_old) {
    print "Updating README.*\n";
    # make into HTML, update and move to proj_dirs
    system("md2html $base_dir/README");
    # README.html is in base directory, needs updating
    $in_txt = read_file("$base_dir/README.html");
    $output = "$base_dir/README.rev.html";

    $in_txt =~ s#$base_dir/README Markdown#README for $full_proj#;
    $in_txt =~ s#</title>#</title>\n<link rel="stylesheet" href="../../resources/common.css">#;
    $in_txt =~ s#body \{ font-size: 12pt; \}\n##;
    open($OUT, '>', $output) or die "unable to open output file $output";
    my @OUTPUT = split /\n/,$in_txt;
    while (@OUTPUT) {
	my $line = shift @OUTPUT;
	print $OUT "$line\n";
    }
    close($OUT);

    copy("$base_dir/README.rev.html", "$proj_dir/docs/README.html");
    unlink("$base_dir/README.rev.html");
    unlink("$base_dir/README.html");
    
    # PDF::Builder only, insert into examples/Column.pl
    if ($project eq 'pdfbuilder') {
        print "PDF::Builder insert README.md into examples/Column.pl\n";
        # README.md is in base directory, needs updating
        my $begin_flag = "# ========= START of README.md insert\n\$content = <<\"END_OF_CONTENT\";\n";
        my $end_flag = "END_OF_CONTENT\n# ========= END of README.md insert\n";
        $in_txt = read_file("$base_dir/README.md");
       #$output = "$base_dir/README.rev.md";

        # in_txt contains entire README.md as one string. update
        $in_txt =~ s#\n\\\*#\n\\\\\*#g;  # ^\* at beginning of line -> ^\\*
        $in_txt =~ s#\$#\\\$#g;     # $ -> \$

	# at this point, we have a modified README.md in $in_txt
	# $out_txt string of examples/Column.pl, remove old README, insert new
	$out_txt = read_file("$base_dir/examples/Column.pl");
	$output = "$base_dir/examples/Column.rev.pl";

	# split $out_txt into three parts: up to begin_flag, after end_flag,
	# and old README in-between (to be replaced)
	my $before = index($out_txt, $begin_flag);
	$in_txt = substr($out_txt, 0, $before).$begin_flag.$in_txt;
	my $after = index($out_txt, $end_flag);
	$in_txt .= substr($out_txt, $after);

        open($OUT, '>', $output) or die "unable to open output file $output";
        my @OUTPUT = split /\n/,$in_txt;
        while (@OUTPUT) {
            my $line = shift @OUTPUT;
            print $OUT "$line\n";
        }
        close($OUT);

	# replace examples/Column.pl by examples/Column.rev.pl
	copy("$base_dir/examples/Column.rev.pl", "$base_dir/examples/Column.pl");
	unlink("$base_dir/examples/Column.rev.pl");
    }

    # copy to proj_dirs, overwriting existing
    copy("$base_dir/README.md", "$proj_dir/docs/README.md");
} # end of updating README files
