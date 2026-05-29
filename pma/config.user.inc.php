<?php
declare(strict_types=1);

$cfg['VersionCheck'] = false;
$cfg['SendErrorReports'] = 'never';
$cfg['ShowGitRevision'] = false;

$cfg['ShowStats'] = false;
$cfg['ShowDbStructureCreation'] = false;
$cfg['ShowDbStructureLastUpdate'] = false;
$cfg['ShowDbStructureLastCheck'] = false;
$cfg['ShowDbStructureComment'] = false;

$cfg['NavigationTreeEnableGrouping'] = true;
$cfg['NavigationTreeDbSeparator'] = '_';

$cfg['NumRecentTables'] = 10;
$cfg['NumFavoriteTables'] = 10;

$i = 1;
if (isset($cfg['Servers'][$i])) {
    $cfg['Servers'][$i]['DisableIS'] = true;
    $cfg['Servers'][$i]['hide_db'] = '^(information_schema|performance_schema|mysql|sys)$';
}
