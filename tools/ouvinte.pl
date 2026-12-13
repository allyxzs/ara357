#!/usr/bin/env perl
# ouvinte.pl — ouvinte TCP mínimo do ARA 357.
# O socket do gawk (/inet/tcp) só escuta em 0.0.0.0 e não permite
# restringir ao loopback (verificado); este ouvinte prende a porta
# ao 127.0.0.1 e entrega cada conexão ao handler HTTP em Awk
# (src/web.awk via comando interno "web-handler"), com o socket
# como stdin/stdout do processo Awk. Só módulos core do Perl.
use strict;
use warnings;
use IO::Socket::INET;

my ($porta, $gawk, @fontes) = @ARGV;
die "Uso: ouvinte.pl <porta> <gawk> -f fonte.awk ...\n" unless $porta && $gawk;

my $ouvinte = IO::Socket::INET->new(
    LocalAddr => '127.0.0.1',
    LocalPort => $porta,
    Proto     => 'tcp',
    Listen    => 16,
    ReuseAddr => 1,
) or die "Erro ao escutar em 127.0.0.1:$porta: $!\n";

print "ARA 357 ouvindo em http://127.0.0.1:$porta/ (Ctrl+C para parar)\n";
$| = 1;

while (my $conexao = $ouvinte->accept) {
    my $pid = fork();
    if (!defined $pid) {
        close $conexao;
        next;
    }
    if ($pid == 0) {
        close $ouvinte;
        open(STDIN,  '<&', $conexao) or exit 1;
        open(STDOUT, '>&', $conexao) or exit 1;
        $ENV{LC_ALL} = 'C';
        exec $gawk, '--bignum', @fontes, '--', 'web-handler';
        exit 1;
    }
    close $conexao;
    # recolhe filhos terminados sem bloquear
    while (waitpid(-1, 1) > 0) { }
}
