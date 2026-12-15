# $Id: smeserver-ddclient.spec,v 1.41 2024/09/04 09:35:26 terryfage Exp $
# Authority: dungog
# Name: Stephen Noble

%define name smeserver-ddclient
%define version 11.1.0
%define release 5

Summary: ddclient panel for SME Server
Name: %{name}
Version: %{version}
Release: %{release}%{?dist}
License: GNU GPL version 2
Group: SMEserver/addon
Source: %{name}-%{version}.tar.xz

BuildRoot: /var/tmp/%{name}-%{version}-%{release}-buildroot
BuildRequires: smeserver-devtools
Obsoletes: sme7-ddclient
BuildArchitectures: noarch
Requires: smeserver-release >= 10.0
#Requires: smeserver-manager >= 0.1.0-24
Requires: ddclient >= 4.0.0-4
Requires: smeserver-formmagick
AutoReqProv: no

%changelog
* Tue Dec 15 2026 Brian Read <brianr@koozali.org> 11.1.0-5.sme
- Fix error from datatable on domain tables about column 5  [SME: 13917]

* Mon Dec 14 2026 Brian Read <brianr@koozali.org> 11.1.0-4.sme
- Fix generated /etc/ddclient/ddclient.conf ownership to ddclient:ddclient (templates.metadata UID + genfilelist attr, PERMS unchanged 0640) [SME: 13907]
- Signal smeserver-ddclient-update in %post (guarded) so template expansion, including ddclient.conf ownership, happens on install/upgrade instead of requiring a manual signal-event [SME: 13907]

* Mon Dec 14 2026 Brian Read <brianr@koozali.org> 11.1.0-3.sme
- Use /run/ddclient/ddclient.pid (not /var/run/...) in ip-up template; require ddclient >= 4.0.0-4 [SME: 13907]

* Mon Dec 14 2026 Brian Read <brianr@koozali.org> 11.1.0-2.sme
- ddclient pid/cache alignment: canonical pid /run/ddclient/ddclient.pid in config only, explicit cache=, drop -pid/touch from drop-in, remove cache ownership from genfilelist and align config attrs with templates.metadata [SME: 13907]

* Sat Dec 12 2026 Brian Read <brianr@koozali.org> 11.1.0-1.sme
- Stop localizing ddclient protocol/provider names in SM2 panel: render them via a display-only protocol map instead of gettext (proper nouns, removed from .lex/.po), fixing broken label entries such as 1984 showing its URL [SME: 13907]
- Fix cmd property name mismatch in SM2 panel [SME: 13907]
- Fix duplicate custom domain detection [SME: 13907]
- Anchor input validation regexes in SM2 controller [SME: 13907]
- Fix SM2 domain-modify signalling wrong event, preventing ddclient.conf expansion [SME: 13907]
- Rework 20Declaration dns mapping: read protocol from dns prop and server from dynserver prop; omit server= for protocols without an explicit server so ddclient uses its built-in default [SME: 13907]
- Add 81ddclient-normalise migration to rewrite legacy panel dns service names to ddclient protocol names, storing the provider server in dynserver [SME: 13907]
- Fix migration setting Content=Primary instead of wwwpublic so migrated domains are recognised as primary site [SME: 13907]
- Reset per-request %ddc_datas state in SM2 main() so stale banners do not reappear in the persistent worker [SME: 13907]
- Align systemd drop-in pid path with 10Headers config (ddclient.pid) [SME: 13907]
- Fix SM2 domain-list localization key case (NO_VIRTUAL_DOMAINS) and malformed HTML [SME: 13907]
- Remove dead do_delete_custom subroutine from SM2 controller [SME: 13907]
- Re-enable custom DNS/protocol provider fields in SM2 create form and add CUSTOMDNS option [SME: 13907]
- Remove stray </td> in SM2 custom-domain list template [SME: 13907]
- Upgrade SM2 panels to current SM2 format: flatten intro paragraphs for browser flow, add TableSort to domain/custom lists, and refactor forms to the dnf-style fieldset/label/control grid [SME: 13907]

* Fri Nov 07 2025 Brian Read <brianr@koozali.org> 11.0.0-9.sme
- Make access to domain properties content more robust. [SME: 13276]
- Finally Sort out permisssions on ddclient.conf [SME: 13276]
- Get the dropdown choices from the ddclient program [SME: 13276]

* Tue Oct 07 2025 Brian Read <brianr@koozali.org> 11.0.0-8.sme
- Apply change from startform to start_form and endform to end_form to CGI panels [SME: 12775-87]

* Fri Oct 03 2025 Brian Read <brianr@koozali.org> 11.0.0-7.sme
- Make UTF8 changes and also fix any potential caching problems [SME: 13209]

* Fri Oct 03 2025 Brian Read <brianr@koozali.org> 11.0.0-6.sme
- Convert en.pm to .lex file [SME: 13212]

* Fri Oct 03 2025 Brian Read <brianr@koozali.org> 11.0.0-5.sme
- Remove smanager-refresh from spec file [SME: 13212]

* Sun May 11 2025 Brian Read <brianr@koozali.org> 11.0.0-4.sme
- Fix generation of cmd option  [SME: 13001]

* Sat May 10 2025 Brian Read <brianr@koozali.org> 11.0.0-3.sme
- Get javascript working and password visible icon [SME: 13001]
- Fix missing cmd in panel
- Delete out of date list of protocols/device/services etc from controller source

* Sat May 10 2025 Brian Read <brianr@koozali.org> 11.0.0-2.sme
- correct $config (remove $) and get protocols, services and devices by interrogating ddclient [SME: 13001]

* Sat May 03 2025 Brian Read <brianr@koozali.org> 11.0.0-1.sme
- Take out restart for createlinks for bootstrap-console-save [SME: 12998]
- and update version 

* Sun Sep 08 2024 fix-e-smith-pkg.sh by Trevor Batley <trevor@batley.id.au> 1.3.0-36.sme
- Fix e-smith references in smeserver-ddclient [SME: 12732]

* Sat Sep 07 2024 cvs2git.sh aka Brian Read <brianr@koozali.org> 1.3.0-35.sme
- Roll up patches and move to git repo [SME: 12338]

* Sat Sep 07 2024 BogusDateBot
- Eliminated rpmbuild "bogus date" warnings due to inconsistent weekday,
  by assuming the date is correct and changing the weekday.

* Wed Sep 04 2024 Terry Fage <terry@fage.id.au> 1.3.0-34.sme
- Update locale 2024-09-04.patch

* Wed May 08 2024 Brian Read <brianr@koozali.org> 1.3.0-33.sme
- change command on ppoe up to use systemd [SME: 12676 ]
- Add console-save and bootrap-console-save to expand template take out post-upgrade [SME: 12675 ]

* Thu Apr 11 2024 John Crisp <jcrisp@safeandsoundit.co.uk> 1.3.0-32.sme
- update NameCheap  [SME: 12598]

* Sun Apr 07 2024 Jean-Philippe Pialasse <jpp@koozali.org> 1.3.0-31.sme
- add fix for namecheap to last patch  [SME: 12598]

* Sun Apr 07 2024 Brian Read <brianr@koozali.org> 1.3.0-30.sme
- Merge template files for Virtual and free form domains and fix incompatibility with 3.11.2 [SME: 12598]
- Localist free form table  [SME: 12600]

* Fri Mar 01 2024 Brian Read <brianr@koozali.org> 1.3.0-29.sme
- Edit Menu entry to conform to new arrangements  [SME: 12493]

* Fri Nov 10 2023 Brian Read <brianr@koozali.org> 1.3.0-28.sme
- Update template for deprecated commands and v3.11.1 ddclient  [SME: 12427]
- Update SM2 code to show all new protocols etc 

* Wed Nov 08 2023 Brian Read <brianr@koozali.org> 1.3.0-27.sme
- Alter require to greater than or equal to 3.11.1  [SME: 12425]

* Mon Feb 13 2023 Brian Read <brianr@bjsystems.co.uk> 1.3.0-26.sme
- Remove 3.10 as a requirement in spec

* Wed Jan 25 2023 Brian Read <brianr@bjsystems.co.uk> 1.3.0-25.sme
- Remove the ddc_ from the front of the (translateble) messages  [SME: 12217]
- Update Template files for changes in conf format and contents for 3.10.0

* Fri Nov 11 2022 Jean-Philippe Pialasse <tests@pialasse.com> 1.3.0-24.sme
- Update locale 2022-11-11 patch

* Sun Feb 20 2022 Brian Read <brianr@bjsystems.co.uk> 1.3.0-23.sme
- Add-DB-entries-for-success-and-failure-notification [SME: 11874]

* Fri Feb 04 2022 John Crisp <jcrisp@safeandsoundit.co.uk> 1.3.0-22.sme
- Fix incorrect zoneedit endpoint [SME:11860]

* Mon Jan 17 2022 Brian Read <brianr@bjsystems.co.uk> 1.3.0-21.sme
- Make-intial-call-to-ddclient-honour-db-entries [SME: 11849]

* Wed Jan 12 2022 John Crisp <jcrisp@safeandsoundit.co.uk> 1.3.0-20
- Fix unit file, add config entries [SME: 11847]

* Mon Dec 20 2021 Brian Read <brianr@bjsystems.co.uk> 1.3.0-19.sme
- Fix-typo-in-description-paragraph [SME: 11812]

* Fri Dec 03 2021 Brian Read <brianr@bjsystems.co.uk> 1.3.0-18.sme
- Add in class to Div id=module declaration in ep file [SME: 11794]

* Thu Nov 11 2021 Brian Read <brianr@bjsystems.co.uk> 1.3.0-17.sme
- Set default urlcheckip back to the dyndns.org service [SME: 11752]

* Wed Sep 08 2021 Terry Fage <terry.fage@gmail.com> 1.3.0-16.sme
- Update locale 2021-09-08.patch

* Tue Aug 31 2021 John Crisp <jcrisp@safeandsoundit.co.uk> 1.3.0-15.sme
- Fix events in ddclient SM2 library [SME:11667]

* Tue Aug 31 2021 John Crisp <jcrisp@safeandsoundit.co.uk> 1.3.0-14.sme
- Fix events in ddclient web script [SME:11667]
- Add service link in domain-create

* Mon Aug 23 2021 Terry Fage <terry.fage@gmail.com> 1.3.0-13.sme
- Update locale 2021-08-23.patch

* Sun Aug 22 2021 Terry Fage <terry.fage@gmail.com> 1.3.0-12.sme
- Update locale 2021-08-21.patch

* Thu Aug 05 2021 John Crisp <jcrisp@safeandsoundit.co.uk> 1.3.0-11.sme
- Fix ddclient.conf perms and wrong link in post-upgrade [SME: 11667]

* Sat Jul 24 2021 Brian Read <brianr@bjsystems.co.uk> 1.3.0-10.sme
- Replace default checkip.dyndns.org with bot.whatismyipaddress.com [SME: 11656]

* Fri Mar 12 2021 Brian Read <brianr@bjsystems.co.uk> 1.3.0-9.sme
- Update code in ip-up.local for systemd [SME: 11450]

* Fri Mar 05 2021 Brian Read <brianr@bjsystems.co.uk> 1.3.0-8.sme
- Correct ExecStart in Service file  [SME: 11370]

* Fri Mar 05 2021 Brian Read <brianr@bjsystems.co.uk> 1.3.0-7.sme
- Update list of services in SM1 [SME: 11414]
- Add in Wantedby in service file dropin

* Sun Jan 10 2021 Brian Read <brianr@bjsystems.co.uk> 1.3.0-6.sme
- Update Createlinks according to bug:10959 [SME: 11320]

* Wed Dec 02 2020 Brian Read <brianr@bjsystems.co.uk> 1.3.0-5.sme
- Update spec file to take out requires smeserver-manager [SME: 10942]

* Wed Jul 22 2020 Brian Read <brianr@bjsystems.co.uk> 1.3.0-4.sme
- fix [SME:10942]

* Tue Jun 30 2020 Brian Read <brianr@bjsystems.co.uk> 1.3.0-3.sme
- Add in extra services from ddclient 3.9.1 [SME:10942 ]

* Mon Jun 29 2020 Brian Read <brianr@bjsystems.co.uk> 1.3.0-2.sme
- Sort out startup with systemd [SME:10942]

* Sun Jun 28 2020 Brian Read <brianr@bjsystems.co.uk> 1.3.0-1.sme
- Roll up all patches for SME10 [SME:10942]

* Thu Jun 11 2020 Brian Read <brianr@bjsystems.co.uk> 1.2.1-17.sme
- Update-for-Apache-Mod-Proxy-based-server2 [SME:10942 ]

* Mon Jun 08 2020 Brian Read <brianr@bjsystems.co.uk> 1.2.1-16.sme
- Add Server Manager2 panels for SME10 [SME:10942 ]

* Tue Dec 31 2019 Brian Read <smeserver@bjsystems.co.uk> 1.2.1-15.sme
- allow @ in username in server manager panel  - needed for Noip service [SME: 10796]

* Sat Dec 07 2019 SME Translation Server <translations@contribs.org> 1.2.1-14.sme
- apply locale 2019-12-07 patch

* Sun Apr 07 2019 Jean-Philipe Pialasse <tests@pialasse.com> 1.2.1-13.sme
- fix missing new line [SME: 10765]
  thank you to Eric Serafin for reporting.

* Sat Jan 19 2019 Jean-Philipe Pialasse <tests@pialasse.com> 1.2.1-12.sme
- fix spdns migrate to spdyn.de [SME: 10593]
- add new way to detect new ip [SME: 9450]

* Sat Dec 02 2017 SME Translation Server <translations@contribs.org> 1.2.1-9.sme
- apply locale 2017-12-02 patch

* Wed Mar 09 2016 JP Pialasse <tests@pialasse.com> 1.2.1-8.sme
- apply locale 2016-03-09 patch

* Sat Sep 12 2015 stephane de labrusse <stephdl@de-labrusse.fr> - 1.2.1-7.sme
- Added smeserver-ddclient-1.2.1-locale-2015-09-12.patch

* Sat Jul 11 2015 stephane de labrusse <stephdl@de-labrusse.fr> - 1.2.1-6.sme
- Added locale smeserver-ddclient-1.2.1-locale-2015-07-11.patch

* Fri Jul 10 2015 stephane de labrusse <stephdl@de-labrusse.fr> - 1.2.1-5.sme
- added spdns.de [SME: 8975]
- added custom fields for dns providers [SME: 8961]
- added custom fields for free domains and panel options to ddclient [SME: 8983]

* Wed Jul 1 2015 stephane de Labrusse <stephdl@de-labrusse.fr> - 1.2.1-3.sme
- add locale smeserver-ddclient-1.2.1-locale-2015-07-01.patch
- add translation missing Namecheap_translation.patch [SME: 8964]

* Tue Jun 16 2015 stephane de Labrusse <stephdl@de-labrusse.fr> - 1.2.1-2.sme
- first import to sme9contribs

* Mon Aug 25 2014 stephane de Labrusse <stephdl@de-labrusse.fr> - 1.2.1-1.sme
- Added the Namecheap protocol [SME:8538]
- Added a db DeamonUpdate 
- Added force ssl

* Tue Jun 10 2014 stephane de Labrusse <stephdl@de-labrusse.fr> - 1.2.0-1.sme
- Initial release to sme9contribs

* Mon Dec 30 2013 JP Pialasse  <tests@pialasse.com> 1.0.0-30.sme
- fix db extras need to migrate [SME: 6494] 
- added misisng prop login

* Tue Dec 3 2013 JP Pialasse  <tests@pialasse.com> 1.0.0-28.sme
- patch fix for translation

* Tue Nov 26 2013 stephane de Labrusse <stephdl@de-labrusse.fr> 1.0.0-27.sme
- 5 more dynamic dns services (DtDNS, Loopia, dnspark.com, OVH DynHost,Noip ,changeip) [SME:8019]

* Thu Jul 25 2013 stephane de Labrusse <stephdl@de-labrusse.fr> 1.0.0-26.sme
- modify the path of template ddclient.conf  [SME: 8018]

* Sun Jul 14 2013 JP Pialasse <tests@pialasse.com> 1.0.0-24.sme
- apply locale 2013-07-14 patch

* Sun Mar 06 2011 SME Translation Server <translations@contribs.org> 1.0.0-23.sme
- apply locale 2011-03-06 patch

* Sun May 23 2010 SME Translation Server <translations@contribs.org> 1.0.0-22.sme
- apply locale 2010-05-23 patch

* Tue Mar 02 2010 SME Translation Server <translations@contribs.org> 1.0.0-21.sme
- apply locale 2010-03-02 patch

* Tue Oct 27 2009 SME Translation Server <translations@contribs.org> 1.0.0-20.sme
- apply locale 2009-10-27 patch

* Wed Oct 21 2009 SME Translation Server <translations@contribs.org> 1.0.0-19.sme
- apply locale 2009-10-21 patch

* Thu Oct  8 2009 Filippo Carletti <filippo.carletti@gmail.com> 1.0.0-18.sme
- Merged dyndns db into domains db
- Template and cgi cleanup
- Fixed template expansion in events

* Mon Aug 24 2009 SME Translation Server <translations@contribs.org> 1.0.0-17.sme
- apply locale 2009-08-24 patch

* Mon Apr 27 2009 SME Translation Server <translations@contribs.org> 1.0.0-16.sme
- apply locale 2009-04-27 patch

* Tue Mar 03 2009 SME Translation Server
- apply locale 2009-03-03 patch

* Sun Mar  1 2009 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-14
- Apply  1 Mar 2009 locale patch [SME: 5018]

* Sat Jan 31 2009 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-13
- Apply 31 Jan 2009 locale patch [SME: 4951]

* Thu Jan  1 2009 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-12
- Apply  1 Jan 2009 locale patch [SME: 4900]

* Sun Nov 30 2008 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-11
- Apply 30 Nov 2008 locale patch

* Wed Nov  5 2008 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-10
- Apply  5 Nov 2008 locale patch

* Tue Oct 14 2008 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-9
- Apply 14 Oct 2008 locale patch

* Tue Jul 1 2008 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-8
- Apply 1 July 2008 locale patch

* Wed Jun 25 2008 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-7
- Apply 25 Jun 2008 locale patch

* Wed May 21 2008 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-6
- Apply 21 May 2008 locale patch

* Mon May 5 2008 Jonathan Martens <smeserver-contribs@snetram.nl> 1.0.0-5
- Apply 5 May 2008 locale patch

* Sat Apr 26 2008 Jonathan Martens  <smeserver-contribs@snetram.nl> 1.0.0-4
- Added 26 April 2008 locale patch
- Add common <base> tags to e-smith-formmagick's general

* Wed Apr 23 2008 Jonathan Martens  <smeserver-contribs@snetram.nl> 1.0.0-3
- Added 23 April 2008 locale patch
- Removed version number from spec file

* Wed Apr 23 2008 Stephen Noble <support@dungog.net> 1.0.0-2
- prepare for import to smecontribs
- links moved to createlinks
- en lexicon split from function
- fr and de lexicons removed, add back in pootle

* Sat Jan 20 2007 Paul Floor <paul@smeserver.us>
- ver 1.0 rel 1: split into smeserver-ddclient and ddclient
- removed heartbeat

* Sun Nov 12 2006 Filali-Ansary Vincent <filali.v@free.fr>
- ver 3.7 rel 1: change for the new ddclient client

* Sat Aug 19 2006 Filali-Ansary Vincent <filali.v@free.fr>
- rel 8: change checkip.sjc.dyndns.org by checkip.dyndns.org

* Mon Aug 7 2006 Filali-Ansary Vincent <filali.v@free.fr>
- rel 7: repair the custom eurodyndns options on ddclient.conf.

* Mon Jul 31 2006 Filali-Ansary Vincent <filali.v@free.fr>
- rel 6: repair the custom dyndns options on ddclient.conf.

* Fri Jun 30 2006 Filali-Ansary Vincent <filali.v@free.fr>
- rel 5: change checkip.dyndns.org by checkip.sjc.dyndns.org

* Tue May 09 2006 Filali-Ansary Vincent <filali.v@free.fr>
- initial release

%description
ddclient panel and config files for SMEServer V10.

%prep
%setup

%build
perl createlinks

%install
rm -rf $RPM_BUILD_ROOT
mkdir -p $RPM_BUILD_ROOT/etc/ddclient
touch $RPM_BUILD_ROOT/etc/ddclient/ddclient.conf
(cd root   ; find . -depth -print | cpio -ldump $RPM_BUILD_ROOT)
rm -f %{name}-%{version}-filelist
/sbin/e-smith/genfilelist $RPM_BUILD_ROOT \
 --dir /etc/ddclient/  'attr(0750,root,ddclient)' \
 --file /etc/ddclient/ddclient.conf  'attr(0640,ddclient,ddclient)' \
> %{name}-%{version}-filelist
echo "%doc COPYING"  >> %{name}-%{version}-filelist 

%clean 
rm -rf $RPM_BUILD_ROOT

%post
# Expand templates (incl. /etc/ddclient/ddclient.conf ownership) and restart
# the service on install/upgrade, instead of leaving a manual
# 'signal-event smeserver-ddclient-update' to the administrator. Guarded so
# installs where the event/system is unavailable cannot fail.
if [ -x /sbin/e-smith/signal-event ] && [ -d /etc/e-smith/events/smeserver-ddclient-update ]; then
    /sbin/e-smith/signal-event smeserver-ddclient-update || :
fi

true


%files -f %{name}-%{version}-filelist
%defattr(-,root,root)