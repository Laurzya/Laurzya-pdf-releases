#!/usr/bin/perl
# Laurzya : lit WebKitWebProcess.core sous OpenBSD et affiche les fonctions en cours au moment du plantage.
# Lecture seule. N'affiche que des adresses et des noms de fonctions, jamais le contenu des documents.
use strict; use warnings;
chdir; my $c = "WebKitWebProcess.core"; my $p = "/usr/local/libexec/webkit2gtk-4.1/WebKitWebProcess";
open(my $f, "<:raw", $c) or die "Fichier $c introuvable\n";
my @s = stat $f; print "taille $s[7], date " . localtime($s[9]) . "\n";
print "demarrage " . localtime(`sysctl -n kern.boottime` =~ /^(\d+)$/ ? $1 : 0) . " ; ", join(" ", grep { /^(webkitgtk41|laurzya-pdf|mesa)/ } split /\n/, `pkg_info -q`), "\n";
sub rd { my ($o, $n) = @_; seek $f, $o, 0; my $b; read $f, $b, $n; $b }
my $e = rd(0, 64); my $po = unpack "Q<", substr $e, 32; my ($ps, $pn) = unpack "S<S<", substr $e, 54;
my @t; my @seg;
for my $i (0 .. $pn - 1) {
  my ($t, $fl, $o, $va, $pa, $fs, $ms) = unpack "L<L<Q<5", rd($po + $i * $ps, $ps);
  push @seg, [$va, $ms, $fl] if $t == 1;
  next unless $t == 4;
  my $n = rd($o, $fs); my $q = 0;
  while ($q + 12 <= length $n) {
    my ($a, $d, $k) = unpack "L<3", substr $n, $q, 12; $q += 12;
    my $nm = unpack "Z*", substr $n, $q, $a; $q += ($a + 3) & ~3; my $b = substr $n, $q, $d; $q += ($d + 3) & ~3;
    printf "signal %d, code %d\n", (unpack "L<4", $b)[2, 3] if $k == 10;
    push @t, [$nm, unpack "Q<17", $b] if $k == 20;
  }
}
sub region { my $x = shift; for (@seg) { return sprintf "%x+%x droits %d", $x - $_->[0], $_->[1], $_->[2] if $x >= $_->[0] && $x < $_->[0] + $_->[1] } "hors memoire" }
my @a;
for (0 .. $#t) { my $r = $t[$_]; push @a, "-o", sprintf("image lookup -a 0x%x", $r->[17]), "-o", sprintf("memory read --force -fA -c%d 0x%x", $_ ? 250 : 1500, $r->[16]); }
open(my $l, "-|", "sh", "-c", 'ulimit -d $(ulimit -Hd); exec "$@" 2>&1', "x", "lldb", "--batch", "-c", $c, @a, $p) or die;
my ($i, $lu, %n) = (-1, 0); my $der = ""; 
while (<$l>) {
  if (/^\(lldb\) image lookup/) { $i++; $lu = 0; my $r = $t[$i];
    printf "== tache %d rip=%x rax=%x rdi=%x rsp=%s\n", $i + 1, $r->[17], $r->[15], $r->[1], region($r->[16]);
    unless ($i) { my @n = qw(rdi rsi rdx rcx r8 r9 r10 r11 r12 r13 r14 r15 rbp rbx); print join(" ", map { "$n[$_]=" . ($r->[$_ + 1] < 2**47 ? sprintf("%x", $r->[$_ + 1]) : "-") } 0 .. $#n), "\n" }
    next }
  my $g = /Summary: (\S+`.*)/ ? "> $1" : (/^0x[0-9a-f]+: 0x[0-9a-f]+ ([^\s-]\S*`.*)/ && !/vtable/) ? "  $1" : next;
  $g =~ s/libwebkit2gtk-4\.1\.so[.\d]*/WK/; $g =~ s/libjavascriptcoregtk-4\.1\.so[.\d]*/JSC/; $g =~ s/\(anonymous namespace\)/anon/g; $g =~ s/\(.*//;
  next if $g eq $der || $lu++ >= ($i ? 4 : 45); $der = $g; print substr($g, 0, 110), "\n";
}
print "FINI\n";
