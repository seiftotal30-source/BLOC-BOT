#!/usr/bin/perl
# Converts the BLOC-BOT thesis LaTeX source into one HTML file that LibreOffice turns into DOCX.
# Phase "build": writes stage.html (with @@IMG:n@@ markers) and jobs.tex (figures and display
#   equations, one per page, rendered by pdflatex with the thesis preamble).
# Phase "embed": replaces the markers with the PNGs job-NN.png as data URIs -> thesis.html.
use strict; use warnings; use utf8;
use MIME::Base64;

my ($mode, $W) = @ARGV;            # W = work dir (forward slashes)
my $T = 'C:/Users/Administrator/Desktop/BLOC-BOT/thesis';
binmode STDOUT, ':encoding(UTF-8)';

sub slurp { my $p = shift; open my $f, '<:encoding(UTF-8)', $p or die "$p: $!"; local $/; my $s = <$f>; close $f; $s }
sub spew  { my ($p, $s) = @_; open my $f, '>:encoding(UTF-8)', $p or die "$p: $!"; print $f $s; close $f }

if ($mode eq 'embed') { embed(); exit 0 }

# ---------------------------------------------------------------- labels, citations
my %lab;
for my $a (glob("$T/main.aux"), glob("$T/chapters/*.aux")) {
  my $s = slurp($a);
  while ($s =~ /\\newlabel\{([^}]+)\}\{\{([^}]*)\}\{([^}]*)\}/g) { $lab{$1} = $2 }
}
my %citeno; my $n = 0;
{ my $b = slurp("$T/main.bbl"); while ($b =~ /\\entry\{([^}]+)\}\{/g) { $citeno{$1} = ++$n unless $citeno{$1} } }
print "labels: ", scalar(keys %lab), "  bib entries: $n\n";

# ---------------------------------------------------------------- brace helpers
# returns (content, index after closing brace) for a group starting at $i (must be '{')
sub grab { my ($s, $i) = @_; my $d = 0; my $st = $i;
  for (my $k = $i; $k < length $s; $k++) { my $c = substr($s, $k, 1);
    if ($c eq '\\') { $k++; next }
    if ($c eq '{') { $d++ } elsif ($c eq '}') { $d--; return (substr($s, $st + 1, $k - $st - 1), $k + 1) if $d == 0 } }
  die "unbalanced at $i: " . substr($s, $i, 60) }
sub skipws { my ($s, $i) = @_; $i++ while $i < length($s) && substr($s, $i, 1) =~ /\s/; $i }
sub optarg { my ($s, $i) = @_; my $j = skipws($s, $i);
  if (substr($s, $j, 1) eq '[') { my $d = 0; for (my $k = $j; $k < length $s; $k++) { my $c = substr($s, $k, 1);
      $d++ if $c eq '['; if ($c eq ']') { $d--; return (substr($s, $j + 1, $k - $j - 1), $k + 1) if !$d } } }
  return (undef, $i) }
# remove \name[opt]{a1}..{aN}
sub rmcmd { my ($s, $name, $na) = @_;
  while ($s =~ /\\\Q$name\E(?![a-zA-Z])\*?/g) { my $st = $-[0]; my $i = $+[0];
    (undef, $i) = optarg($s, $i);
    for (1 .. $na) { $i = skipws($s, $i); last unless substr($s, $i, 1) eq '{'; (undef, $i) = grab($s, $i) }
    substr($s, $st, $i - $st) = ''; pos($s) = $st }
  $s }
# replace \name{x} by f(x) innermost-safe via grab
sub mapcmd { my ($s, $name, $f) = @_;
  while ($s =~ /\\\Q$name\E(?![a-zA-Z])\s*(?=\{)/g) { my $st = $-[0]; my ($c, $e) = grab($s, $+[0]);
    my $r = $f->($c); substr($s, $st, $e - $st) = $r; pos($s) = $st + length($r) > $st ? $st : $st }
  $s }
# find \begin{env}..\end{env} (nesting aware) from pos; returns (start, bodystart, bodyend, end)
sub findenv { my ($s, $env, $from) = @_; my $b = index($s, "\\begin{$env}", $from); return () if $b < 0;
  my $d = 0; my $k = $b;
  while (1) { my $nb = index($s, "\\begin{$env}", $k); my $ne = index($s, "\\end{$env}", $k);
    die "no end for $env" if $ne < 0;
    if ($nb >= 0 && $nb < $ne) { $d++; $k = $nb + 1 } else { $d--; if ($d == 0) { return ($b, $b + length("\\begin{$env}"), $ne, $ne + length("\\end{$env}")) } $k = $ne + 1 } } }

# ---------------------------------------------------------------- math to text
my %sym = (alpha=>'α',beta=>'β',gamma=>'γ',delta=>'δ',Delta=>'Δ',epsilon=>'ε',theta=>'θ',lambda=>'λ',mu=>'μ',pi=>'π',
  rho=>'ρ',sigma=>'σ',Sigma=>'Σ',tau=>'τ',phi=>'φ',varphi=>'φ',omega=>'ω',Omega=>'Ω',times=>'×',cdot=>'·',approx=>'≈',
  pm=>'±',le=>'≤',leq=>'≤',ge=>'≥',geq=>'≥',neq=>'≠',to=>'→',rightarrow=>'→',leftarrow=>'←',infty=>'∞',circ=>'°',
  degree=>'°',ldots=>'…',dots=>'…',cdots=>'⋯',sum=>'Σ',partial=>'∂',propto=>'∝',sim=>'~',ll=>'≪',gg=>'≫',
  textdegree=>'°',textmu=>'µ',div=>'÷',prime=>'′',ohm=>'Ω');
sub mathtext { my $m = shift;
  for my $c (qw(text textrm mathrm operatorname mathit mathbf boldsymbol mbox)) { $m = mapcmd($m, $c, sub { $_[0] }) }
  1 while $m =~ s/\\[dt]?frac\s*\{([^{}]*)\}\s*\{([^{}]*)\}/fr($1,$2)/e;
  1 while $m =~ s/\\sqrt\s*\{([^{}]*)\}/√($1)/;
  $m =~ s/\\left\s*([()\[\]|.])/$1 eq '.' ? '' : $1/ge; $m =~ s/\\right\s*([()\[\]|.])/$1 eq '.' ? '' : $1/ge;
  $m =~ s/\\left\\\{/{/g; $m =~ s/\\right\\\}/}/g;
  $m =~ s/\\(?:qquad)/\x{2003}\x{2003}/g; $m =~ s/\\quad/\x{2003}/g; $m =~ s/\\[,:;]/\x{2009}/g; $m =~ s/\\!//g; $m =~ s/~/\x{a0}/g;
  $m =~ s/\\([a-zA-Z]+)/exists $sym{$1} ? $sym{$1} : "\\$1"/ge;
  1 while $m =~ s/\^\s*\{([^{}]*)\}/<sup>$1<\/sup>/; $m =~ s/\^\s*(\\?[^\s\\{}<])/<sup>$1<\/sup>/g;
  1 while $m =~ s/_\s*\{([^{}]*)\}/<sub>$1<\/sub>/;  $m =~ s/_\s*(\\?[^\s\\{}<])/<sub>$1<\/sub>/g;
  $m =~ s/\\%/%/g; $m =~ s/\\([{}])/$1/g; $m =~ s/[{}]//g; $m =~ s/\\[a-zA-Z]+\s*//g;
  $m =~ s/\s+/ /g; $m =~ s/^\s+|\s+$//g; $m }
sub fr { my ($a, $b) = @_; $a = "($a)" if $a =~ /[-+ ]/; $b = "($b)" if $b =~ /[-+ \\×·]/; "$a/$b" }

# ---------------------------------------------------------------- inline text
my @hold;
sub hold { push @hold, $_[0]; "\x{E000}" . $#hold . "\x{E001}" }
sub unhold { my $s = shift; 1 while $s =~ s/\x{E000}(\d+)\x{E001}/$hold[$1]/g; $s }
my %acc = ("'" => {e=>'é',E=>'É',a=>'á',i=>'í',o=>'ó',u=>'ú'}, '`' => {e=>'è',a=>'à',u=>'ù'}, '^' => {e=>'ê',a=>'â',i=>'î',o=>'ô',u=>'û'},
  '"' => {e=>'ë',i=>'ï',o=>'ö',u=>'ü',a=>'ä'}, 'c' => {c=>'ç',C=>'Ç'});
sub cites { my @k = split /\s*,\s*/, shift; my @n = sort { $a <=> $b } map { $citeno{$_} // do { warn "cite? $_\n"; () } } @k;
  my @o; my $i = 0;
  while ($i < @n) { my $j = $i; $j++ while $j + 1 < @n && $n[$j + 1] == $n[$j] + 1;
    if ($j - $i >= 2) { push @o, "[$n[$i]]–[$n[$j]]" } else { push @o, "[$n[$_]]" for $i .. $j } $i = $j + 1 }
  join ', ', @o }
sub refno { my $k = shift; my $v = $lab{$k}; unless (defined $v) { warn "ref? $k\n"; return '??' } $v }

sub inl { my $s = shift;
  $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g;
  $s =~ s/\\begin\{(?:minipage|flushright|flushleft|quote)\}(\[[^\]]*\])?(\{[^{}]*\})?//g; $s =~ s/\\end\{(?:minipage|flushright|flushleft|quote)\}//g;
  $s =~ s/\\vspace\*?\s*\{[^{}]*\}//g;
  # math first
  $s =~ s/\\\((.*?)\\\)/hold(mathtext($1))/gse;
  $s =~ s/(?<!\\)\$(.+?)(?<!\\)\$/hold(mathtext($1))/gse;
  $s = mapcmd($s, 'footnote', sub { hold('<span style="font-size:10pt">[' . inl_esc($_[0]) . ']</span>') });
  $s = mapcmd($s, 'url', sub { hold($_[0]) });
  $s =~ s/\\href\s*\{([^{}]*)\}\s*\{([^{}]*)\}/$2/g;
  $s =~ s/\\cite\s*(?:\[[^\]]*\])?\s*\{([^{}]*)\}/cites($1)/ge;
  $s =~ s/\\eqref\s*\{([^{}]*)\}/'(' . refno($1) . ')'/ge;
  $s =~ s/\\(?:ref|autoref)\s*\{([^{}]*)\}/refno($1)/ge;
  $s =~ s/\\pageref\s*\{[^{}]*\}//g;
  $s =~ s/\\label\s*\{[^{}]*\}//g;
  $s =~ s/\\makebox\s*\[[^\]]*\]\s*\{\\dotfill\}/'.' x 40/ge;
  $s =~ s/\\dotline\s*\{[^{}]*\}/'.' x 30/ge;
  $s = mapcmd($s, 'paragraph', sub { '<b>' . $_[0] . '</b>' . "\x{a0}" });
  my %tag = (textbf => ['<b>', '</b>'], emph => ['<i>', '</i>'], textit => ['<i>', '</i>'], textsl => ['<i>', '</i>'],
    texttt => ['<span style="font-family:\'Courier New\'">', '</span>'], textsuperscript => ['<sup>', '</sup>'],
    textsubscript => ['<sub>', '</sub>'], underline => ['<u>', '</u>'], textsc => ['', ''], mbox => ['', ''],
    textnormal => ['', ''], textrm => ['', ''], nolinkurl => ['', ''], en => ['', '']);
  for my $c (keys %tag) { $s = mapcmd($s, $c, sub { $tag{$c}[0] . $_[0] . $tag{$c}[1] }) }
  $s = mapcmd($s, $_, sub { '' }) for qw(phantom vspace hspace);
  $s =~ s/\\textcolor\s*\{[^{}]*\}/\\x/g; $s =~ s/\\color\s*\{[^{}]*\}//g;
  $s =~ s/\\makebox\s*(\[[^\]]*\])?//g; $s =~ s/\\parbox\s*\{[^{}]*\}//g;
  # accents
  $s =~ s/\\(['`^"])\s*\{?([a-zA-Z])\}?/$acc{$1}{$2} \/\/ $2/ge; $s =~ s/\\c\s*\{([cC])\}/$acc{c}{$1}/ge;
  # symbols
  $s =~ s/\\ldots(\{\})?/…/g; $s =~ s/\\dots(\{\})?/…/g; $s =~ s/\\textdegree(\{\})?/°/g; $s =~ s/\\textmu(\{\})?/µ/g;
  $s =~ s/\\textpm(\{\})?/±/g; $s =~ s/\\texttimes(\{\})?/×/g; $s =~ s/\\S(?![a-zA-Z])/§/g; $s =~ s/\\textasciitilde(\{\})?/~/g;
  $s =~ s/\\LaTeX(\{\})?/LaTeX/g; $s =~ s/\\TeX(\{\})?/TeX/g; $s =~ s/\\today/ /g; $s =~ s/\\dotfill/'.' x 30/ge;
  $s =~ s/\\&amp;/&amp;/g; $s =~ s/\\%/%/g; $s =~ s/\\_/_/g; $s =~ s/\\#/#/g; $s =~ s/\\\$/\$/g;
  $s =~ s/\\textbackslash(\{\})?/\\\\/g;
  $s =~ s/\\\\(\[[^\]]*\])?/<br\/>/g;
  $s =~ s/---/—/g; $s =~ s/--/–/g; $s =~ s/``/“/g; $s =~ s/''/”/g; $s =~ s/`/‘/g;
  $s =~ s/\\,/\x{2009}/g; $s =~ s/\\ / /g; $s =~ s/~/\x{a0}/g; $s =~ s/\\-//g; $s =~ s/\\@//g;
  # drop remaining commands (keep their argument text)
  $s =~ s/\\(?:small|footnotesize|scriptsize|tiny|normalsize|large|Large|LARGE|huge|centering|raggedright|raggedleft|noindent|medskip|bigskip|smallskip|hfill|par|clearpage|newpage|protect|relax|selectfont|bfseries|itshape|normalfont|ttfamily|newline|linebreak|allowbreak|x)(?![a-zA-Z])\s*//g;
  $s =~ s/\\([a-zA-Z]+)\*?\s*/warnc($1)/ge;
  $s =~ s/(?<!\\)[{}]//g;
  $s =~ s/[ \t\r\n]+/ /g; $s =~ s/^ +| +$//g;
  unhold($s) }
my %warned; sub warnc { my $c = shift; warn "drop \\$c\n" unless $warned{$c}++; '' }
sub inl_esc { my $s = shift; $s =~ s/&amp;/&/g; $s =~ s/&lt;/</g; $s =~ s/&gt;/>/g; inl($s) }

# ---------------------------------------------------------------- blocks
my @jobs;              # [type, tex]
my (@lof, @lot);
my ($chap, $sec, $sub, $ssub, $app) = (0, 0, 0, 0, 0);
my ($figc, $tabc, $eqc) = (0, 0, 0);
our $pre = 0;
sub chapno { $app ? chr(64 + $chap) : $chap }

sub job { my ($kind, $tex) = @_; push @jobs, [$kind, $tex]; '@@IMG:' . $#jobs . '@@' }

sub caption_of { my $b = shift; my ($short, $long);
  if ($b =~ /\\caption\s*(?=[\[{])/g) { my $i = $+[0]; my $st = $-[0]; ($short, $i) = optarg($b, $i); $i = skipws($b, $i);
    ($long, $i) = grab($b, $i); substr($b, $st, $i - $st) = '' }
  my $label; if ($b =~ s/\\label\s*\{([^{}]*)\}//) { $label = $1 }
  return ($b, $short, $long, $label) }

sub figure { my $body = shift; $body =~ s/^\s*\[[^\]]*\]//;
  my ($b, $short, $long, $label) = caption_of($body); $figc++;
  my $no = $label && $lab{$label} ? $lab{$label} : chapno() . ".$figc";
  my $img = job('fig', $b);
  push @lof, [$no, inl($short // $long)];
  "<p class=\"fig\" align=\"center\">$img</p>\n<p class=\"cap\" align=\"center\"><b>Figure $no:</b> " . inl($long) . "</p>\n" }

sub tabular_html { my ($env, $body) = @_; my $i = 0;
  $body =~ s/^\s*\[[^\]]*\]//;                                   # [pos]
  my $nargs = $env eq 'tabularx' ? 2 : 1; for (1 .. $nargs) { $i = skipws($body, $i); (undef, $i) = grab($body, $i) }
  $body = substr($body, $i);
  $body =~ s/\\endhead|\\endfirsthead|\\endfoot|\\endlastfoot|\\addlinespace(\[[^\]]*\])?|\\hline|\\cmidrule(\([^)]*\))?\{[^}]*\}//g;
  $body =~ s/\\toprule|\\bottomrule//g;
  my ($head, $rest) = (undef, $body);
  if ($body =~ /\\midrule/) { ($head, $rest) = split /\\midrule/, $body, 2 }
  $rest =~ s/\\midrule//g;
  my $h = "<table border=\"1\" cellspacing=\"0\" cellpadding=\"4\" width=\"100%\" style=\"border-collapse:collapse\">\n";
  for my $part ([$head, 1], [$rest, 0]) { my ($txt, $ish) = @$part; next unless defined $txt;
    for my $row (split /\\\\(?:\[[^\]]*\])?/, $txt) { next if $row =~ /^\s*$/;
      $h .= "<tr>";
      for my $cell (split /(?<!\\)&/, $row, -1) { my $cs = 1;
        if ($cell =~ /^\s*\\multicolumn\s*\{(\d+)\}/) { $cs = $1; my $j = $+[0]; $j = skipws($cell, $j); (undef, $j) = grab($cell, $j);
          $j = skipws($cell, $j); ($cell) = grab($cell, $j) }
        my $t = inl($cell); my $tg = $ish ? 'th' : 'td';
        $h .= "<$tg" . ($cs > 1 ? " colspan=\"$cs\"" : '') . ($ish ? ' align="left"' : '') . ">$t</$tg>" }
      $h .= "</tr>\n" } }
  $h . "</table>\n" }

sub table { my $body = shift; $body =~ s/^\s*\[[^\]]*\]//;
  my ($b, $short, $long, $label) = caption_of($body); $tabc++;
  my $no = $label && $lab{$label} ? $lab{$label} : chapno() . ".$tabc";
  push @lot, [$no, inl($short // $long)];
  my $html = "<p class=\"cap\" align=\"center\"><b>Table $no:</b> " . inl($long) . "</p>\n";
  for my $env (qw(tabularx longtable tabular)) { my @e = findenv($b, $env, 0); next unless @e;
    $html .= tabular_html($env, substr($b, $e[1], $e[2] - $e[1])); last }
  $html }

sub itemize { my $body = shift; my @it = split /\\item(?![a-zA-Z])/, $body; shift @it;
  "<ul>\n" . join('', map { my $t = $_; my $lb = ''; if ($t =~ s/^\s*\[([^\]]*)\]//) { $lb = '<b>' . inl($1) . '</b> ' } "<li>$lb" . inl($t) . "</li>\n" } @it) . "</ul>\n" }

sub dispmath { my ($tex, $numbered) = @_; my $label; $label = $1 if $tex =~ s/\\label\s*\{([^{}]*)\}//;
  $tex =~ s/\n\s*\n/\n/g;
  my $no = ''; if ($numbered) { $eqc++; $no = $label && $lab{$label} ? $lab{$label} : chapno() . ".$eqc" }
  my $img = job('math', $tex);
  "<p class=\"eq\" align=\"center\">$img" . ($no ? "\x{2003}\x{2003}($no)" : '') . "</p>\n" }

sub listing { my $p = shift; my $path = "$T/$p"; my $s = slurp($path);
  $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s =~ s/\t/    /g;
  "<p class=\"cap\"><span style=\"font-family:'Courier New'\">" . inl($p =~ s/^\.\.\///r) . "</span></p>\n<pre style=\"font-family:'Courier New';font-size:7.5pt\">$s</pre>\n" }

sub heading { my ($cmd, $star, $title) = @_; my $t = inl($title);
  if ($cmd eq 'chapter') {
    if ($star) { return "<h1 style=\"page-break-before:always\">$t</h1>\n" }
    if ($pre) { $pre = 0 } else { $chap++; ($sec, $sub, $ssub, $figc, $tabc, $eqc) = (0) x 6 }
    my $lead = $app ? 'Appendix ' . chapno() : "Chapter $chap";
    return "<h1 style=\"page-break-before:always\">$lead: $t</h1>\n" }
  return "<h2>$t</h2>\n" if $star && $cmd eq 'section';
  if ($cmd eq 'section') { $sec++; ($sub, $ssub) = (0, 0); return "<h2>" . chapno() . ".$sec $t</h2>\n" }
  if ($cmd eq 'subsection') { $sub++; $ssub = 0; return "<h3>" . chapno() . ".$sec.$sub $t</h3>\n" }
  if ($cmd eq 'subsubsection') { $ssub++; return "<h4>" . chapno() . ".$sec.$sub.$ssub $t</h4>\n" } }

sub blocks { my $s = shift;
  # strip setup commands
  $s = rmcmd($s, 'addcontentsline', 3); $s = rmcmd($s, 'addtocontents', 2); $s = rmcmd($s, 'markboth', 2);
  $s = rmcmd($s, 'renewcommand', 2); $s = rmcmd($s, 'setlength', 2); $s = rmcmd($s, 'lstset', 1);
  $s = rmcmd($s, 'setcounter', 2); $s = rmcmd($s, 'chaptermark', 1);
  $s =~ s/\\(?:phantomsection|cleardoublepage|clearpage|newpage)(?![a-zA-Z])//g;
  if ($s =~ s/\\appendix(?![a-zA-Z])//) { $app = 1; $chap = 0 }
  # a file holding exactly one numbered chapter: number it now, so floats and equations get it
  my @nch = $s =~ /\\chapter\s*(?:\[[^\]]*\])?\s*\{/g;
  if (@nch == 1) { $chap++; ($sec, $sub, $ssub, $figc, $tabc, $eqc) = (0) x 6; $pre = 1 }
  my @blk; my $ph = sub { push @blk, $_[0]; "\n\n\x{E002}" . $#blk . "\x{E003}\n\n" };
  # environments, in document order: find the earliest of the block environments each time
  my @envs = qw(figure table longtable equation itemize enumerate center lstlisting align);
  while (1) { my $best; for my $e (@envs) { my @r = findenv($s, $e, 0); next unless @r;
      $best = [$e, @r] if !$best || $r[0] < $best->[1] }
    last unless $best; my ($e, $b0, $b1, $b2, $b3) = @$best; my $body = substr($s, $b1, $b2 - $b1);
    my $h = $e eq 'figure' ? figure($body)
          : $e eq 'table' ? table($body)
          : $e eq 'longtable' ? tabular_html('longtable', $body)
          : $e eq 'equation' || $e eq 'align' ? dispmath($body, 1)
          : $e eq 'itemize' || $e eq 'enumerate' ? itemize($body)
          : $e eq 'center' ? blocks($body)
          : "<pre>$body</pre>\n";
    substr($s, $b0, $b3 - $b0) = $ph->($h) }
  $s =~ s/(?<!\\)\\\[(.*?)(?<!\\)\\\]/$ph->(dispmath($1, 0))/gse;
  $s =~ s/\\lstinputlisting\s*(?:\[[^\]]*\])?\s*\{([^{}]*)\}/$ph->(listing($1))/ge;
  while ($s =~ /\\(chapter|section|subsection|subsubsection)(\*?)\s*(?:\[[^\]]*\])?\s*(?=\{)/g) {
    my ($st, $c, $star) = ($-[0], $1, $2); my ($t, $e) = grab($s, $+[0]);
    my $h = heading($c, $star, $t); my $r = $ph->($h); substr($s, $st, $e - $st) = $r; pos($s) = $st + length $r }
  my $out = '';
  for my $p (split /\n\s*\n/, $s) { next if $p =~ /^\s*$/;
    if ($p =~ /^\s*\x{E002}(\d+)\x{E003}\s*$/) { $out .= $blk[$1]; next }
    my $t = inl($p); next if $t eq '';
    $out .= "<p>$t</p>\n" }
  $out =~ s/\x{E002}(\d+)\x{E003}/$blk[$1]/g;
  $out }

sub texfile { my $p = shift; my $s = slurp("$T/$p"); $s =~ s/(?<!\\)%[^\n]*//g; $s }

# ---------------------------------------------------------------- title page and abstract
sub titlepage {
  my $tm = slurp("$T/title_main.tex"); my ($title) = $tm =~ /\\thesistitle\}\{([^\n]*)\}\s*$/m; my ($sub) = $tm =~ /\\thesissubtitle\}\{([^\n]*)\}\s*$/m;
  my $logo = job('raw', "$T/figures/ufas-logo.jpeg");
  my $dots = '.' x 30;
  return <<"H";
<p align="center" style="font-size:14pt" dir="rtl">الجمهورية الجزائرية الديمقراطية الشعبية</p>
<p align="center" style="font-size:10pt">People's Democratic Republic of Algeria</p>
<p align="center" style="font-size:14pt" dir="rtl">وزارة التعليم العالي والبحث العلمي</p>
<p align="center" style="font-size:10pt">Ministry of Higher Education and Scientific Research</p>
<table width="100%" border="0" cellspacing="0" cellpadding="2"><tr>
<td width="36%" style="font-size:10pt">Setif 1 University – Ferhat Abbas<br/>Faculty of Technology<br/>Department of Electronics<br/>Branch of Electronics</td>
<td width="28%" align="center">$logo</td>
<td width="36%" align="right" dir="rtl" style="font-size:10pt">جامعة سطيف 1 - فرحات عباس<br/>كلية التكنولوجيا<br/>قسم الإلكترونيك<br/>شعبة الإلكترونيك</td></tr></table>
<table width="100%" border="0"><tr><td><b>Ref.:</b> $dots</td><td align="right" dir="rtl"><b>المرجع:</b> $dots</td></tr></table>
<p align="center" style="font-size:24pt"><b>Master's Thesis</b></p>
<p align="center" style="font-size:16pt"><b>Presented to the</b></p>
<table align="center" border="0" cellpadding="2"><tr><td align="right"><b>Department:</b></td><td>Electronics</td></tr>
<tr><td align="right"><b>Domain:</b></td><td>Science and Technology</td></tr>
<tr><td align="right"><b>Branch:</b></td><td>Electronics</td></tr>
<tr><td align="right"><b>Speciality:</b></td><td>Embedded Systems Electronics</td></tr></table>
<p align="center" style="font-size:16pt"><b>Carried out by:</b></p>
<p align="center" style="font-size:14pt"><b>Mr. CHARAD Seif Ali</b><br/>and<br/><b>Mr. CHETIOUI Wassim</b></p>
<p align="center" style="font-size:24pt"><b>Topic</b></p>
<p align="center" style="font-size:20pt"><b>@{[inl($title)]}</b></p>
<p align="center" style="font-size:16pt">@{[inl($sub)]}</p>
<p align="center">Defended on: <b>$dots</b></p>
<p align="center">Before the examination committee composed of:</p>
<table align="center" border="0" cellpadding="3">
<tr><td>Members:</td><td>$dots</td><td></td><td>Univ. Setif 1</td><td>President</td></tr>
<tr><td></td><td>Dr. HAMANI Miloud</td><td>MCB</td><td>Univ. Setif 1</td><td>Supervisor</td></tr>
<tr><td></td><td>$dots</td><td></td><td>Univ. Setif 1</td><td>Examiner</td></tr></table>
<p align="center"><b>Academic Year: 2025–2026</b></p>
H
}
sub abstract { my $s = slurp("$T/abstract/abstract.tex"); $s =~ s/(?<!\\)%[^\n]*//g;
  ($s) = $s =~ /\\begin\{document\}(.*)\\end\{document\}/s;
  my $out = '';
  my @parts = split /(\\begin\{otherlanguage\}\{\w+\}|\\end\{otherlanguage\})/, $s; my $lang = 'english';
  for my $p (@parts) { if ($p =~ /\\begin\{otherlanguage\}\{(\w+)\}/) { $lang = $1; next } if ($p =~ /\\end\{otherlanguage\}/) { $lang = 'english'; next }
    my $rtl = $lang eq 'arabic' ? ' dir="rtl" align="right"' : '';
    for my $para (split /\n\s*\n/, $p) { next if $para =~ /^\s*$/;
      while ($para =~ s/^\s*\\head\s*\{([^{}]*)\}//) { my $h = inl($1);
        $out .= $h eq 'Abstract' ? "<h1 style=\"page-break-before:always\">Abstract</h1>\n" : "<p$rtl style=\"font-size:14pt\"><b>$h</b></p>\n" }
      next if $para =~ /^\s*$/; $out .= "<p$rtl>" . inl($para) . "</p>\n" } }
  $out }

# ---------------------------------------------------------------- bibliography from the PDF
sub biblio { my $txt = `pdftotext -enc UTF-8 "$T/main.pdf" - 2>nul`; utf8::decode($txt);
  my @pg = split /\f/, $txt; my ($a, $b);
  for my $i (0 .. $#pg) { if (!defined $a && $pg[$i] =~ /^\s*References\s*$/m && $pg[$i] =~ /^\s*\[1\]/m) { $a = $i }
    if (defined $a && !defined $b && $i > $a && $pg[$i] =~ /^\s*(Appendix A|Chapter A|A\s*$)/m && $pg[$i] !~ /^\s*\[\d+\]/m) { $b = $i } }
  die "no references found" unless defined $a; $b //= $a + 4;
  my @lines; for my $i ($a .. $b - 1) { push @lines, split /\n/, $pg[$i] }
  my (@e, $cur);
  for my $l (@lines) { $l =~ s/\s+$//; next if $l =~ /^\s*$/ || $l =~ /^\s*References\s*$/ || $l =~ /^\s*\d+\s*$/;
    if ($l =~ /^\s*\[(\d+)\]\s*(.*)$/) { push @e, $cur if $cur; $cur = [$1, $2]; next }
    next unless $cur;
    if ($cur->[1] =~ /([a-z])-$/ && $cur->[1] !~ /\S*[\/.]\S*-$/) { $cur->[1] =~ s/-$//; $cur->[1] .= $l =~ s/^\s+//r } else { $cur->[1] .= ' ' . ($l =~ s/^\s+//r) } }
  push @e, $cur if $cur;
  print "references parsed: ", scalar(@e), "\n";
  my $h = "<h1 style=\"page-break-before:always\">References</h1>\n";
  for (@e) { my $t = $_->[1]; if ($t =~ /^(.*Available:\s*)(.+)$/) { my ($p, $u) = ($1, $2); $u =~ s/\s+//g; $t = $p . $u } $t =~ s/&/&amp;/g; $t =~ s/</&lt;/g; $h .= "<p style=\"margin-left:0.6in;text-indent:-0.6in\">[$_->[0]]\x{2003}$t</p>\n" }
  $h }

# ---------------------------------------------------------------- assemble
my $front = '';
$front .= titlepage();
$front .= blocks(texfile('chapters/front_dedication.tex'));
$front .= blocks(texfile('chapters/front_acknowledgements.tex'));
my $toc = "<h1 style=\"page-break-before:always\">Contents</h1>\n<p>\@\@TOC\@\@</p>\n";
my $body = '';
$body .= blocks(texfile('chapters/front_abbreviations.tex'));
$body .= blocks(texfile("chapters/$_.tex")) for qw(general_introduction ch1_generalities ch2_design ch3_realisation general_conclusion);
$body .= biblio();
$body .= blocks(texfile('chapters/appendices.tex'));
$body .= abstract();
my $lof = "<h1 style=\"page-break-before:always\">List of Figures</h1>\n" . join('', map { "<p>Figure $_->[0]\x{2003}$_->[1]</p>\n" } @lof);
my $lot = "<h1 style=\"page-break-before:always\">List of Tables</h1>\n" . join('', map { "<p>Table $_->[0]\x{2003}$_->[1]</p>\n" } @lot);

my $css = <<'C';
body { font-family: "Times New Roman"; font-size: 12pt; }
p { font-family: "Times New Roman"; font-size: 12pt; text-align: justify; margin-top: 0; margin-bottom: 6pt; line-height: 150%; }
p.cap { font-size: 11pt; text-align: center; margin-bottom: 12pt; line-height: 115%; }
p.fig, p.eq { text-align: center; line-height: 100%; }
h1 { font-family: "Times New Roman"; font-size: 20pt; margin-top: 24pt; margin-bottom: 18pt; }
h2 { font-family: "Times New Roman"; font-size: 15pt; margin-top: 18pt; margin-bottom: 8pt; }
h3 { font-family: "Times New Roman"; font-size: 13pt; margin-top: 14pt; margin-bottom: 6pt; }
h4 { font-family: "Times New Roman"; font-size: 12pt; margin-top: 12pt; margin-bottom: 6pt; }
td, th { font-family: "Times New Roman"; font-size: 10.5pt; line-height: 115%; vertical-align: top; text-align: left; }
li { font-family: "Times New Roman"; font-size: 12pt; line-height: 150%; text-align: justify; }
C
my $html = "<!DOCTYPE html>\n<html><head><meta charset=\"utf-8\"><title>BLOC-BOT thesis</title><style>$css</style></head><body>\n"
  . $front . $toc . $lof . $lot . $body . "</body></html>\n";
spew("$W/stage.html", $html);

# jobs.tex
my $jt = "\\documentclass[12pt,a4paper]{report}\n\\input{preamble}\n\\pagestyle{empty}\n\\begin{document}\n";
my @raw;
for my $i (0 .. $#jobs) { my ($k, $tex) = @{$jobs[$i]};
  if ($k eq 'raw') { push @raw, "$i\t$tex"; $jt .= "\\clearpage\\thispagestyle{empty}\\rule{1pt}{1pt}\n"; next }
  if ($k eq 'fig') { $jt .= "\\clearpage\\thispagestyle{empty}\n\\noindent\\begin{minipage}{\\textwidth}\\centering\n$tex\n\\end{minipage}\n" }
  else { $jt .= "\\clearpage\\thispagestyle{empty}\n\\[ $tex \\]\n" } }
$jt .= "\\end{document}\n";
spew("$W/jobs.tex", $jt);
spew("$W/raw.txt", join("\n", @raw) . "\n");
print "jobs: ", scalar(@jobs), "  figures: ", scalar(@lof), "  tables: ", scalar(@lot), "\n";

# ---------------------------------------------------------------- embed
sub embed {
  my $h = slurp("$W/stage.html");
  my %raw; for (split /\n/, slurp("$W/raw.txt")) { my ($i, $p) = split /\t/; $raw{$i} = $p if defined $p }
  my @png = sort glob("$W/job-*.png");
  $h =~ s/\@\@IMG:(\d+)\@\@/img($1, \%raw, \@png)/ge;
  spew("$W/thesis.html", $h); print "embedded\n" }
sub img { my ($i, $raw, $png) = @_; my ($file, $type, $dpi);
  if ($raw->{$i}) { ($file, $type, $dpi) = ($raw->{$i}, 'jpeg', 0) } else { ($file, $type, $dpi) = ($png->[$i], 'png', 220) }
  open my $f, '<:raw', $file or die "$file: $!"; local $/; my $d = <$f>; close $f;
  my ($w, $hh);
  if ($type eq 'png') { ($w, $hh) = unpack('NN', substr($d, 16, 8)); $w = int($w * 96 / $dpi); $hh = int($hh * 96 / $dpi) }
  else { ($w, $hh) = (150, 0) }
  if ($w > 600) { $hh = int($hh * 600 / $w) if $hh; $w = 600 }
  my $sz = $hh ? "width=\"$w\" height=\"$hh\"" : "width=\"$w\"";
  "<img src=\"data:image/$type;base64," . encode_base64($d, '') . "\" $sz>" }
