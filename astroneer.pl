#!/usr/bin/perl -w
#
# see http://search.cpan.org/~atrak/NetPacket-0.04/

use strict;

BEGIN {
	push @INC,"perl";
	push @INC,"build/perl";
	push @INC,"NetPacket-0.04";
};
use IO::Socket;

use nfqueue;

use NetPacket::IP qw(IP_PROTO_TCP);
use NetPacket::IP qw(IP_PROTO_UDP);
use NetPacket::TCP;
use NetPacket::UDP;
use Socket qw(AF_INET AF_INET6);

my $q;

# This is the public IP address of your router
my $ext_ip = "154.49.80.41";
# This is the LAN IP address of the astroneer bridge interface
my $local_ip = "10.10.10.249";
# This is the server LAN IP address
my $server_ip = "10.10.10.1";
# This is the LAN IP address of your router
my $router_ip = "10.10.10.252";
my(%dest_ip_by_port);
sub cleanup()
{
#	print "unbind\n";
	$q->unbind(AF_INET);
#	print "close\n";
	$q->close();
}

sub cb()
{
	my ($payload) = @_;
#	print "Perl callback called!\n";
	if ($payload) {
#		print "len: " . $payload->get_length() . "\n";

		my $ip_obj = NetPacket::IP->decode($payload->get_data());
#		print $ip_obj, "\n";
#		print("\n$ip_obj->{src_ip} => $ip_obj->{dest_ip} $ip_obj->{proto}\n");
#		print "Id: " . $payload->swig_id_get() . "\n";

		if($ip_obj->{proto} == IP_PROTO_UDP) {
			# decode the UDP header
			my $udp_obj = NetPacket::UDP->decode($ip_obj->{data});

#			print("$ip_obj->{src_ip}:$udp_obj->{src_port} => $ip_obj->{dest_ip}:$udp_obj->{dest_port}\n");
			if($udp_obj->{dest_port}==8888 && $ip_obj->{dest_ip} eq $local_ip)
			{
				my $sock = IO::Socket::INET->new(
					Proto    => 'udp',
					LocalPort => $udp_obj->{src_port},
					PeerPort => $udp_obj->{dest_port},
					PeerAddr => $server_ip,
				) or die "Could not create socket: $!\n";

#				print "Packet to send to server. Rework to: ".$ip_obj->{src_ip}.":".$udp_obj->{src_port}." => "
#						.$server_ip.":".$udp_obj->{dest_port}."\n";
				$sock->send($udp_obj->{data}) or die "Send error: $!\n";
				$payload->set_verdict($nfqueue::NF_DROP);
				$dest_ip_by_port{$udp_obj->{src_port}} = $ip_obj->{src_ip};
				return;
			}
			elsif($udp_obj->{src_port}==8888 && $ip_obj->{dest_ip} eq $local_ip)
			{

				my $sock = IO::Socket::INET->new(
					Proto    => 'udp',
					LocalPort => $udp_obj->{src_port},
					PeerPort => $udp_obj->{dest_port},
					PeerAddr => $router_ip,
				) or die "Could not create socket: $!\n";

#				print "Packet reply from server. Rework to: ".$ip_obj->{src_ip}.":".$udp_obj->{src_port}." => "
#						.$router_ip.":".$udp_obj->{dest_port}."\n";

				$sock->send($udp_obj->{data}) or die "Send error: $!\n";
				$payload->set_verdict($nfqueue::NF_DROP);
				$dest_ip_by_port{$udp_obj->{src_port}} = $ip_obj->{src_ip};
				return;
			}
			elsif($udp_obj->{src_port}==8888)
			{

				my $sock = IO::Socket::INET->new(
					Proto    => 'udp',
					LocalPort => $udp_obj->{src_port},
					PeerPort => $udp_obj->{dest_port},
					PeerAddr => $dest_ip_by_port{$udp_obj->{dest_port}},
				) or die "Could not create socket: $!\n";

#				print "Mapping ".$dest_ip_by_port{$udp_obj->{dest_port}}."\n";
#				print "Fwd to: ". $dest_ip_by_port{$udp_obj->{dest_port}}.":".$udp_obj->{dest_port}."\n";

				$sock->send($udp_obj->{data}) or die "Send error: $!\n";
				$payload->set_verdict($nfqueue::NF_DROP);
				return;
			}
		}
		else
		{
			$payload->set_verdict($nfqueue::NF_ACCEPT);
		}
	}
}

print "Starting\n";
$q = new nfqueue::queue();

#$SIG{INT} = "cleanup";

print "setting callback\n";
$q->set_callback(\&cb);

print "open\n";
$q->fast_open(0, AF_INET);

$q->set_queue_maxlen(5000);

while(1)
{
 print "trying to run\n";
 $q->try_run();
}

print "Stopped\n";

