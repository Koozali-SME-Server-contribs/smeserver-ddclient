package SrvMngr::Controller::Ddclient;

#----------------------------------------------------------------------
# heading     : Network
# description : Dynamic Clients
# navigation  : 6000 450
#
# name   : ddclient,    method : get,   url : /ddclient,     ctlact : Ddclient#main
# name   : ddclient3,   method : post,  url : /ddclient3,    ctlact : Ddclient#do_updateparams
# name   : ddclient1,   method : get,   url : /ddclient1,    ctlact : Ddclient#do_summary_domain
# name   : ddclient2,   method : get,   url : /ddclient2,    ctlact : Ddclient#do_summary_custom
# name   : ddclient4,   method : post,  url : /ddclient4,    ctlact : Ddclient#do_delete_domain
# name   : ddclient5,   method : get,   url : /ddclient5,    ctlact : Ddclient#do_update_domain
# name   : ddclient6,   method : get,   url : /ddclient6,    ctlact : Ddclient#do_create_custom
# name   : ddclient7,   method : post,  url : /ddclient7,    ctlact : Ddclient#do_create_custom_actual
# name   : ddclient8,   method : post,  url : /ddclient8,    ctlact : Ddclient#do_update_domain
#
# routes : end
#
# Documentation: https://wiki.contribs.org/Ddclient
#
use strict;
use warnings;
use Mojo::Base 'Mojolicious::Controller';

use constant FALSE => 0;
use constant TRUE  => 1;

use Locale::gettext;
use SrvMngr::I18N;
use SrvMngr qw(theme_list init_session);

use Data::Dumper;
use esmith::util;
use esmith::HostsDB::UTF8;
use esmith::ConfigDB::UTF8;
use esmith::AccountsDB::UTF8;

my $db;
my $adb;
my $domaindb;
my $edb;

my %ddc_datas = ();

sub get_devices_names {
	#
	# Router/Firewall devices from which it can get ip address
	#
	# Automatic loading of the devices from the ddclient program
	my $output = `ddclient -list-devices`;
	my @lines;
	for my $line (split /\n/, $output) {
		next if $line =~ /^\s*$/;  # skip empty lines
		if ($line =~ /^(.+?)\s+(\S+)$/) {
			my ($label, $id) = ($1, $2);
			push @lines, [ $label, $id ];
		}
	}
	return \@lines;
}

sub get_web_services_names {
	##
	## Web Services from which it can get ip address
	##
	# Automatic loading of the services from the ddclient program
	my $output = `ddclient -list-web-services`;
	my @lines;
	for my $line (split /\n/, $output) {
		next if $line =~ /^\s*$/;  # skip empty lines
		if ($line =~ /^(.+)\s+(\S+)$/) {
			my ($label, $id) = ($1, $2);
			push @lines, [ $label, $id ];
		}
	}
	return \@lines;
}
	
sub get_dns_labels {
    #
    # dns service names
    #
  	# Automatic loading of the dns services from the ddclient program
	my $c = shift;
	my @protocols = ( [ $c->l('CUSTOMDNS'), 'CUSTOMDNS' ] );
	my $output = `ddclient -list-protocols`;
	for my $line (split /\n/, $output) {
		next unless $line =~ /\S/; # skip empty lines
		chomp($line);
		my $label = display_protocol($line);
		push @protocols, [ $label, $line ];
	}
	return \@protocols;
}

sub main {
    #
    # Initial page - full summary of parameters etc
    # Initial para from the Wiki.
    #
    my $c = shift;
    # Reset per-request state in the persistent worker so banners/state from a
    # previous request do not reappear on this fresh page load.
    %ddc_datas = ();
    $ddc_datas{"first"} = 'DESCRIPTION';
    do_display( $c, %ddc_datas );
}

sub do_display {
    #
    # Front Summary page
    #
    my $c = shift;
    $c->app->log->info( $c->log_req );

    $db  = esmith::ConfigDB::UTF8->open();
	$adb = esmith::AccountsDB::UTF8->open();
	$domaindb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/domains') or die "Unable to open domains db";
	$edb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/ddclient') or $edb = esmith::ConfigDB::UTF8->create('/home/e-smith/db/ddclient');

    my $title = $c->l('FORM_TITLE');
    my $modul = '';
    $ddc_datas{trt} = 'LIST';
    my $trt = "LIST";

    $ddc_datas{"params"} = get_params($c);
    my @domains     = get_domain_table($c);
    my @FreeDomains = get_custom_table($c);

    my $emptydom  = ( scalar @domains == 0 );
    my $emptycust = ( scalar @FreeDomains == 0 );

    my $Labels = (
        [  
			[ $c->l('SME external Interface') => "smeIF" ],
			[ $c->l('SME configuration DB') => 'smeCMD' ],
			[ $c->l('web') => 'web' ],
			[ $c->l('Router/Firewall') => 'router' ],
			[ $c->l('Interface') => 'if' ],
			[ $c->l('IP') => 'ip' ],
			[ $c->l('Command') => 'cmdv4' ]
		]
    );

    $c->stash(
        title        => $title,
        modul        => $modul,
        ddc_datas    => \%ddc_datas,
        domains      => \@domains,
        freedomains  => \@FreeDomains,
        methodlabels => $Labels,
        dnslabels 	 => ddclient_protocol_options($c),
        devices  	 => ddclient_device_options($c),
        webservices  => ddclient_web_services_options($c),
        emptydom     => $emptydom,
        emptycust    => $emptycust
    );
    $ddc_datas{'trt'} = $trt;
    $c->stash( title => $title, modul => $modul, ddc_datas => \%ddc_datas );
    $c->render( template => 'ddclient' );

}

sub do_updateparams {
    #
    # Called to update the parameters relating to the Ip address of the server
    #
    my $c = shift;
    $db  = esmith::ConfigDB::UTF8->open();
	$domaindb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/domains') or die "Unable to open domains db";
	$ddc_datas{"first"} = '';
    $ddc_datas{"success"} = pushParams($c);
    do_display($c);
}

sub do_update_domain {
    #
    #Called to update/delete the ddclient for a specific inbuilt domain
    #
    my $c = shift;
    my $title = $c->l("MODIFY_TITLE");
    my $retmsg;
    $db  = esmith::ConfigDB::UTF8->open();
	$adb = esmith::AccountsDB::UTF8->open();
	$domaindb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/domains') or die "Unable to open domains db";
	$edb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/ddclient') or $edb = esmith::ConfigDB::UTF8->create('/home/e-smith/db/ddclient');
    if ( $c->param("Route") eq "ddclient2" ) {    #Route is hidden field
        $retmsg = performModifyCustom($c);
    }
    else {
        $retmsg = performModifyDomain($c);
    }
	$ddc_datas{"first"} = '';
    if ( $retmsg eq "ok" ) {
        my $dns    = $c->param('dns');
        my $domain = $c->param('domainname');
        $ddc_datas{"success"} = $c->l( "SUCCESSFULLY_MODIFIED", $domain,
            display_protocol( $dns ) );
        do_display( $c, %ddc_datas );
    }
    else {
        $ddc_datas{"error"} = $retmsg;

        #Back to input panel to correct error
        do_summary_domain($c);
    }
}

sub do_create_custom {
    #
    # Create custom domain
    #
    my $c     = shift;
    my $title = $c->l("CREATE_TITLE");
    my $modul = '';
    my $trt   = "NEW";
    $db  = esmith::ConfigDB::UTF8->open();
	$adb = esmith::AccountsDB::UTF8->open();
	$domaindb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/domains') or die "Unable to open domains db";
	$edb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/ddclient') or $edb = esmith::ConfigDB::UTF8->create('/home/e-smith/db/ddclient');

    $ddc_datas{trt} = $trt;
    $c->stash(
        title     => $title,
        modul     => $modul,
        ddc_datas => \%ddc_datas,
        dnslabels => get_dns_labels($c),
        devices => get_devices_names($c),
        webservices => get_web_services_names($c)
    );
    $c->render( template => 'ddclient' );
}

sub do_create_custom_actual {
    my $c      = shift;
    $db  = esmith::ConfigDB::UTF8->open();
	$adb = esmith::AccountsDB::UTF8->open();
	$domaindb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/domains') or die "Unable to open domains db";
	$edb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/ddclient') or $edb = esmith::ConfigDB::UTF8->create('/home/e-smith/db/ddclient');
	$ddc_datas{"first"} = '';
    my $retmsg = performCreateCustom($c);
    if ( $retmsg eq "ok" ) {
        my $dns    = $c->param('dns');
        my $domain = $c->param('domainname');
        $ddc_datas{"success"} = $c->l( "SUCCESSFULLY_DELETED", $domain,
            display_protocol( $dns ) );
        do_display( $c, %ddc_datas );
    }
    else {
        $ddc_datas{"error"} = $retmsg;

        #Back to input panel to correct error
        do_create_custom($c);
    }

}

sub do_summary_custom {
    #
    # Display delete or modify panel for custom domain
    #
    my $c     = shift;
    my $title = $c->l("MODIFY_TITLE");
    my $modul = '';
    my $trt   = $c->param("trt");
    $db  = esmith::ConfigDB::UTF8->open();
	$adb = esmith::AccountsDB::UTF8->open();
	$domaindb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/domains') or die "Unable to open domains db";
	$edb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/ddclient') or $edb = esmith::ConfigDB::UTF8->create('/home/e-smith/db/ddclient');

    #Extract domain stuff from DB
    my @results
        = get_custom_table( $c, $c->param("Domain") );   #Returns just one row

    $ddc_datas{"Domain_details"} = $results[0];

    $ddc_datas{'trt'} = $trt;
    $c->stash(
        title     => $title,
        modul     => $modul,
        ddc_datas => \%ddc_datas,
        dnslabels => get_dns_labels($c),
        devices => get_devices_names($c),
        webservices => get_web_services_names($c)
    );
    $c->render( template => 'ddclient' );
}

sub do_summary_domain {
    #
    # Display delete or modify panel for inbuilt domain
    # param trt = MOD or DEL
    #
    my $c     = shift;
    my $title = $c->l("MODIFY_TITLE");
    my $modul = '';
    my $trt   = $c->param("trt");

    $db  = esmith::ConfigDB::UTF8->open();
	$adb = esmith::AccountsDB::UTF8->open();
	$domaindb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/domains') or die "Unable to open domains db";
	$edb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/ddclient') or $edb = esmith::ConfigDB::UTF8->create('/home/e-smith/db/ddclient');
#Extract domain stuff from DB
    my @results
        = get_domain_table( $c, $c->param("Domain") );   #Returns just one row

    $ddc_datas{"Domain_details"} = $results[0];
    $ddc_datas{'trt'} = $trt;
    $c->stash(
        title     => $title,
        modul     => $modul,
        ddc_datas => \%ddc_datas,
        dnslabels => get_dns_labels($c),
        devices   => get_devices_names($c),
        webservices => get_web_services_names($c)
    );
    $c->render( template => 'ddclient' );
}

sub do_delete_domain {
    #
    # Actually clearout the inbuilt domain
    # Return to initial page with message at the top.
    #
    my $c      = shift;
    my $route  = $c->current_route;
    my $title  = $c->l("REMOVE_TITLE");
    my $modul  = '';
    my $retmsg = "";
    my $domain = $c->param("Domain");
    $db  = esmith::ConfigDB::UTF8->open();
	$adb = esmith::AccountsDB::UTF8->open();
	$domaindb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/domains') or die "Unable to open domains db";
	$edb = esmith::ConfigDB::UTF8->open('/home/e-smith/db/ddclient') or $edb = esmith::ConfigDB::UTF8->create('/home/e-smith/db/ddclient');
	$ddc_datas{"first"} = '';

    #Delete it and return to front summary panel - depends on route domain or custom
    if ( $c->param("Route") eq "ddclient2" ) {    #Route is hidden field
        $retmsg = performDeleteCustom( $c, $domain );
    }
    else {
        $retmsg = performDeleteDomain( $c, $domain );
    }

    if ( $retmsg eq "ok" ) {
        $ddc_datas{"success"} = $c->l( "SUCCESSFULLY_DELETED", $domain,
            display_protocol( $c->param("dns") ) );
    }
    else { $ddc_datas{"error"} = $retmsg; }
    do_display( $c, %ddc_datas );

}

sub get_domain_table {
    #
    # Return full table of all domains OR just the details for the specified one
    #
    my ( $c, $findDomain ) = @_;    #$c and domain to find
    $findDomain = FALSE if ( scalar(@_) <= 1 );
    my $key;
    my @virtualDomains = ();
    foreach my $domain ( $domaindb->get_all_by_prop( type => 'domain' ) ) {
        $key = $domain->key;
        push( @virtualDomains, $key );
    }
    my $numDomains = @virtualDomains;
    if ( $numDomains == 0 ) { return () }
    else {
        my $domain;
        my @virtualDomains2d = ();

        foreach $domain ( sort @virtualDomains ) {
            my %properties = $domaindb->get($domain)->props;
            my $test = $domaindb->get($domain) || '';
            my %extraprops;
            if ( $test ne '' ) {
                %extraprops = $domaindb->get($domain)->props;
            }

            my $content;
            # Make a bit more robust.
			if (defined $properties{'Content'} && $properties{'Content'} eq 'wwwpublic') {
				$content = $c->l('PRIMARY_SITE');
			} else {
				# To avoid passing undefined to $c->l, ensure Content is defined or use a fallback
				my $content_key = defined $properties{'Content'} ? $properties{'Content'} : '';
				$content = $c->l('CONTENT', $content_key);
			}

            my $public;
            my %thisrow;
            if ( $test eq '' ) {
                %thisrow = (
                    "Domain"         => $domain,
                    "Description"    => $properties{'Description'},
                    "Content"        => $content,
                    "dns"            => "",
                    "Publication"    => "",
                    "customprotocol" => "",
                    "customdns"      => "",
                    "login"          => "",
                    "password"       => "",
                    "mx"             => ""
                );
                push( @virtualDomains2d, \%thisrow );
            }
            else {
                %thisrow = (
                    "Domain"         => $domain,
                    "Description"    => $properties{'Description'},
                    "Content"        => $content,
                    "dns"            => $extraprops{'dns'},
                    "Publication"    => (defined $extraprops{dns} ? display_protocol($extraprops{dns}) : ''),
                    "customprotocol" => $properties{"customprotocol"},
                    "customdns"      => $properties{"customdns"},
                    "login"          => $properties{"login"},
                    "password"       => $properties{"password"},
                    "mx"             => $properties{"mx"},
                );
                push( @virtualDomains2d, \%thisrow );

            }
            if ($findDomain) {
                if ( $domain eq $findDomain ) {
                    @virtualDomains2d = ();    #Just return matching one
                    push( @virtualDomains2d, \%thisrow );
                    last;
                }
            }    #Found the one needed
        }
        return @virtualDomains2d;    #Return the lot
    }
}

sub get_custom_table {
    #
    # Return full table of all domains OR just the details for the specified one
    #
    my ( $c, $findDomain ) = @_;    #$c and domain to find
    $findDomain = FALSE if ( scalar(@_) <= 1 );
    my $key;
    my @FreeDomains = ();
    foreach my $domain ( $edb->get_all_by_prop( type => 'ddhost' ) ) {
        $key = $domain->key;
        push( @FreeDomains, $key );
    }
    my $numDomains    = @FreeDomains;
    my @freedomains2d = ();
    if ( $numDomains > 0 ) {
        foreach my $domain ( sort @FreeDomains ) {
            my $vals    = $edb->get($domain);
            my $content = $vals->prop('desc');
            my $publish = $vals->prop('dns');
            my %thisrow = (
                'Domain'      => $domain,
                "Description" => $content,
                "dns"         => $publish,
                "Publication" => display_protocol( $publish )
                ,    #msg ddc prefix for ddclient
                "customprotocol" => $vals->prop("customprotocol"),
                "customdns"      => $vals->prop("customdns"),
                "login"          => $vals->prop("login"),
                "password"       => $vals->prop("password"),
                "mx"             => $vals->prop("mx"),

            );

            push( @freedomains2d, \%thisrow );
            if ($findDomain) {
                if ( $domain eq $findDomain ) {
                    @freedomains2d = ();    #Just return matching one
                    push( @freedomains2d, \%thisrow );
                    last;
                }
            }    #Found the one needed

        }
    }
    return @freedomains2d;
}

sub get_params {
    my $c            = shift;
    my $ddretrieve   = $db->get('ddclient');
    my $ExtIF        = $db->get('ExternalInterface');
    my $DeamonUpdate = $ddretrieve->prop('DeamonUpdate') || '300';
    my $urlcheckip = $ddretrieve->prop('urlcheckip') || 'checkip.dyndns.org';
    my $ssl        = $ddretrieve->prop('SSL') || 'yes';
    my $method     = $ddretrieve->prop('method') || 'web';
    my $Extinterface = $ddretrieve->prop('Extinterface') || '';
    my $cmd          = $ddretrieve->prop('cmd') || '/usr/sbin/e-smith/getmyip';
    my $forceIP      = $ddretrieve->prop('ForceIP') || '';
    my $fwlogin      = $ddretrieve->prop('fwlogin') || '';
    my $fwpassword   = $ddretrieve->prop('fwpassword') || '';
    my $res          = {
        "ssl"          => $ssl,
        "DeamonUpdate" => $DeamonUpdate,
        "method"       => $method,
        "Extinterface" => $Extinterface,
        "cmdv4"          => $cmd,
        "ForceIP"      => $forceIP,
        "urlcheckip"   => $urlcheckip,
        "FWlogin"	   => $fwlogin,
        "FWpassword"   => $fwpassword
    };
    return $res;
}

sub pushParams {
    my $c                 = shift;
    my $retrievedeamonupdate      = $c->param('retrievedeamonupdate');
    my $retrieverouter            = $c->param('retrieverouter');
    my $retrievewebservice        = $c->param('retrievewebservice');
    my $retrieveurlcheckip        = $c->param('retrieveurlcheckip');
    my $retrievessl               = $c->param('retrievessl');
    my $retrievemethod    = $c->param('retrievemethod');
    my $retrieveinterface = $c->param('retrieveinterface');
    my $retrievecmd       = $c->param('retrievecmd');
    my $retrieveip        = $c->param('retrieveip');
    my $retrievefwlogin   = $c->param('retrieverouterlogin');
    my $retrievefwpassword   = $c->param('retrieverouterpassword');
    
    #print 1 / 0; #Crash

    my $ddclient = $db->get('ddclient');
    $ddclient->set_prop( 'urlcheckip'   => $retrievewebservice || $retrieveurlcheckip );
    $ddclient->set_prop( 'DeamonUpdate' => $retrievedeamonupdate );
    $ddclient->set_prop( 'SSL'          => $retrievessl );
    $ddclient->set_prop( 'method'       => $retrievemethod );
    if ($retrievemethod eq 'router') {    
		$ddclient->set_prop( 'Extinterface' => $retrieverouter );
	} else {
		$ddclient->set_prop( 'Extinterface' => $retrieveinterface );
	}
    $ddclient->set_prop( 'cmd'            => $retrievecmd );
    $ddclient->set_prop( 'ForceIP'      => $retrieveip );
    $ddclient->set_prop( 'fwlogin'      => $retrievefwlogin );
    $ddclient->set_prop( 'fwpassword'   => $retrievefwpassword );

    $domaindb->reload();

    system( "/sbin/e-smith/signal-event", "smeserver-ddclient-update" );

    return $c->l('SUCCESSFULLY_MODIFIED_RETRIEVE_IP');
}

# We seem to be missing a Create Domain here
# sub performCreateDomain

sub performModifyDomain {
    my $c = shift;

    #------------------------------------------------------------
    # Validate parameters and untaint them
    #------------------------------------------------------------

    my $domainName = $c->param('domainName');
    if ( $domainName =~ /^([a-zA-Z0-9\-\.]+)$/ ) {
        $domainName = $1;
    }
    else {
        return $c->l( 'DOMAIN_NAME_VALIDATION_ERROR', $domainName );
    }

    my $domainLogin = $c->param('login');
    if ( $domainLogin =~ /^([\-\'\w][\-\'\w\s\.\@]*)$/ ) {
        $domainLogin = $1;
    }
    else {
        return $c->l( 'DOMAIN_LOGIN_VALIDATION_ERROR', $domainLogin );
    }

    my $domainPassword = $c->param('password');
    if ( $domainPassword =~ /^(.*)$/ ) {
        $domainPassword = $1;
    }
    else {
        return $c->l( 'DOMAIN_PASSWORD_VALIDATION_ERROR',
            $domainPassword );
    }

    my $domainMX       = $c->param('mx');
    my $customDNS      = $c->param('customdns');
    my $customPROTOCOL = $c->param('customprotocol');

    my $dns = $c->param('dns');
    if ( $dns eq 'CUSTOMDNS' ) {
        if ( $customDNS =~ /^([a-zA-Z0-9\-\.]+)$/ ) {
            $customDNS = $1;
        }
        else {
            return $c->l( 'CUSTOMDNS_VALIDATION_ERROR', $domainName );
        }
    }

    #------------------------------------------------------------
    # Looks good. Find out if this domain has been taken
    # or if the domain is a reserved to provide a secured webserver
    # for a previous domain
    #------------------------------------------------------------
    #    my $dns = $c->param ('dns');

    my $dom = $domaindb->get($domainName);

    $dom->set_prop( 'dns'            => $dns );
    $dom->set_prop( 'login'          => $domainLogin );
    $dom->set_prop( 'password'       => $domainPassword );
    $dom->set_prop( 'mx'             => $domainMX );
    $dom->set_prop( 'customdns'      => $customDNS );
    $dom->set_prop( 'customprotocol' => $customPROTOCOL );

    $domaindb->reload();

    system( "/sbin/e-smith/signal-event", "domain-modify" );
    return "ok";
}

sub performDeleteDomain {
    my ( $c, $domain ) = @_;

    #------------------------------------------------------------
    # Attempt to delete domain
    #------------------------------------------------------------

    if ( $domain =~ /^([a-zA-Z0-9\-\.]+)$/ ) {
        $domain = $1;
    }
    else {
        return $c->l( 'ERROR_WHILE_REMOVING_DOMAIN', $domain );
    }

    my $value = $domaindb->get($domain);
    unless ($value) {
        return $c->l( 'NONEXISTENT_DOMAIN_ERROR', $domain );
    }

    my %properties = $value->props;
    my $type       = $properties{'type'};
    if ( $type ne 'domain' ) {
        return $c->l( 'NONEXISTENT_DOMAIN_ERROR', $domain );
    }

    my $evalue = $domaindb->get($domain);

    $evalue->set_prop( 'dns'            => '' );
    $evalue->set_prop( 'login'          => '' );
    $evalue->set_prop( 'password'       => '' );
    $evalue->set_prop( 'customdns'      => '' );
    $evalue->set_prop( 'customprotocol' => '' );

    $domaindb->reload();

    system( "/sbin/e-smith/signal-event", "domain-modify" );

    return "ok";
}

sub performCreateCustom {
    my ($c) = shift;

    #------------------------------------------------------------
    # Validate parameters and untaint them
    #------------------------------------------------------------

    my $domainName = $c->param('domainName');
    if ( $domainName =~ /^([a-zA-Z0-9\-\.]+)$/ ) {
        $domainName = $1;
    }
    else {
        return $c->l( 'DOMAIN_NAME_VALIDATION_ERROR', $domainName );
    }

    # Ensure the domain name is not already in use in either database
    if ( defined $edb->get($domainName) || defined $domaindb->get($domainName) ) {
        return $c->l( 'DOMAIN_NAME_ALREADY_EXIST', $domainName );
    }

    my $domainDesc  = $c->param('desc');
    my $domainLogin = $c->param('login');
    if ( $domainLogin =~ /^([\-\'\w][\-\'\w\s\.\@]*)$/ ) {
        $domainLogin = $1;
    }
    else {
        return $c->l( 'DOMAIN_LOGIN_VALIDATION_ERROR', $domainLogin );
    }

    my $domainPassword = $c->param('password');
    if ( $domainPassword =~ /^(.*)$/ ) {
        $domainPassword = $1;
    }
    else {
        return $c->l( 'DOMAIN_PASSWORD_VALIDATION_ERROR',
            $domainPassword );
    }

    my $domainMX       = $c->param('mx');
    my $customDNS      = $c->param('customdns');
    my $customPROTOCOL = $c->param('customprotocol');

    my $dns = $c->param('dns');
    if ( $dns eq 'CUSTOMDNS' ) {
        if ( $customDNS =~ /^([a-zA-Z0-9\-\.]+)$/ ) {
            $customDNS = $1;
        }
        else {
            return $c->l( 'CUSTOMDNS_VALIDATION_ERROR', $domainName );
        }
    }

    #------------------------------------------------------------
    # Looks good. Find out if this domain has been taken
    # or if the domain is a reserved to provide a secured webserver
    # for a previous domain
    #------------------------------------------------------------

    my %properties = ();
    $properties{'type'}           = 'ddhost';
    $properties{'dns'}            = $dns;
    $properties{'login'}          = $domainLogin;
    $properties{'password'}       = $domainPassword;
    $properties{'mx'}             = $domainMX;
    $properties{'desc'}           = $domainDesc;
    $properties{'customdns'}      = $customDNS;
    $properties{'customprotocol'} = $customPROTOCOL;
    $edb->new_record( $domainName, \%properties );

    system( "/sbin/e-smith/signal-event", "domain-create" );
    return "ok";

}

sub performModifyCustom {
    my $c = shift;

    #------------------------------------------------------------
    # Validate parameters and untaint them
    #------------------------------------------------------------

    my $domainName = $c->param('domainName');
    if ( $domainName =~ /^([a-zA-Z0-9\-\.]+)$/ ) {
        $domainName = $1;
    }
    else {
        return $c->l( 'DOMAIN_NAME_VALIDATION_ERROR', $domainName );
    }

    my $domainLogin = $c->param('login');
    if ( $domainLogin =~ /^([\-\'\w][\-\'\w\s\.\@]*)$/ ) {
        $domainLogin = $1;
    }
    else {
        return $c->l( 'DOMAIN_LOGIN_VALIDATION_ERROR', $domainLogin );
    }

    my $domainPassword = $c->param('password');
    if ( $domainPassword =~ /^(.*)$/ ) {
        $domainPassword = $1;
    }
    else {
        return $c->l( 'DOMAIN_PASSWORD_VALIDATION_ERROR',
            $domainPassword );
    }

    my $domainMX       = $c->param('mx');
    my $customDNS      = $c->param('customdns');
    my $customPROTOCOL = $c->param('customprotocol');

    my $dns = $c->param('dns');
    if ( $dns eq 'CUSTOMDNS' ) {
        if ( $customDNS =~ /^([a-zA-Z0-9\-\.]+)$/ ) {
            $customDNS = $1;
        }
        else {
            return $c->l( 'CUSTOMDNS_VALIDATION_ERROR', $domainName );
        }
    }

    #------------------------------------------------------------
    # Looks good. Find out if this domain has been taken
    # or if the domain is a reserved to provide a secured webserver
    # for a previous domain
    #------------------------------------------------------------
    #    my $dns = $c->param ('dns');

    my $dom = $edb->get($domainName);

    $dom->set_prop( 'dns'            => $dns );
    $dom->set_prop( 'login'          => $domainLogin );
    $dom->set_prop( 'password'       => $domainPassword );
    $dom->set_prop( 'mx'             => $domainMX );
    $dom->set_prop( 'customdns'      => $customDNS );
    $dom->set_prop( 'customprotocol' => $customPROTOCOL );

    $domaindb->reload();

    system( "/sbin/e-smith/signal-event", "domain-modify" );
    return "ok";
}

sub performDeleteCustom {
    my ( $c, $domain ) = @_;

    #------------------------------------------------------------
    # Attempt to delete domain
    #------------------------------------------------------------

    if ( $domain =~ /^([a-zA-Z0-9\-\.]+)$/ ) {
        $domain = $1;
    }
    else {
        return $c->l( 'ERROR_WHILE_REMOVING_DOMAIN', $domain );
    }

    my $evalue = $edb->get($domain);
    unless ($evalue) {
        return $c->l( 'NONEXISTENT_DOMAIN_ERROR', $domain );
    }

    my %properties = $evalue->props;
    my $type       = $properties{'type'};

    if ( $type ne 'ddhost' ) {
        return $c->l( 'NONEXISTENT_DOMAIN_ERROR', $domain );

    }

    $evalue->delete;
    $edb->reload();

    system( "/sbin/e-smith/signal-event", "domain-delete" );
    return "ok";
}

#Routines to extract protocols, services and devices from ddclient and present them for select options
sub ddclient_web_services_options {
    my $output = qx(ddclient -list-web-services 2>/dev/null);
    my @options;

    for my $line (split /\n/, $output) {
        next unless $line =~ /^(\S+)\s+(\S+)/;
        my ($service, $url) = ($1, $2);
        # You can use the service name as both label and value, or include the URL in the label for clarity
        push @options, [ "$service ($url)", $service ];
    }

    return \@options;
}

# Friendly display labels for ddclient protocol ids.
#
# `ddclient -list-protocols` emits short, internal protocol ids (e.g.
# dyndns2, changeip, cloudflare). Most are already readable as-is, but a
# few are cryptic or lowercased brand tokens. We map only the ones worth a
# friendlier name here. This is a display-only alias; it is intentionally
# NOT routed through the gettext machinery, because protocol/provider names
# are proper nouns that should not be translated (and this avoids the old
# practice of shipping dozens of identity translation entries).
my %PROTOCOL_DISPLAY = (
    '1984'          => '1984 Hosting',
    'dyndns1'       => 'DynDNS',
    'dyndns2'       => 'DynDNS',
    'dyndns3'       => 'DynDNS',
    'changeip'      => 'ChangeIP',
    'dslreports'    => 'DSL Reports',
    'enom'          => 'eNom',
    'mythicdyn'     => 'Mythic Beasts',
    'nfsn'          => 'NearlyFreeSpeech.net',
    'njalla'        => 'Njalla',
    'nsupdate'      => 'nsupdate (BIND)',
    'regfishde'     => 'RegFish.de',
);

sub display_protocol {
    my ($id) = @_;
    return '' unless defined $id && length $id;
    return $PROTOCOL_DISPLAY{ lc $id } // $id;
}

sub ddclient_protocol_options {
    my $output = qx(ddclient -list-protocols 2>/dev/null);
    my @options;

    for my $line (split /\n/, $output) {
        $line =~ s/^\s+|\s+$//g;  # Trim whitespace
        next unless $line;        # Skip empty lines
        push @options, [ $line, $line ];  # [label, value]
    }

    return \@options;
}

sub ddclient_device_options {
    my $output = qx(ddclient -list-devices 2>/dev/null);
    my @options;

    for my $line (split /\n/, $output) {
        $line =~ s/^\s+|\s+$//g;  # Trim whitespace
        next unless $line;        # Skip empty lines
        my ($id, $name) = split(/\s+/, $line, 2);
        next unless $id && $name;
        push @options, [ $name, $id ];  # [label, value]
    }

    return \@options;
}



1;