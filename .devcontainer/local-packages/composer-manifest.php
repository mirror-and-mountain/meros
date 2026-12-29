<?php

$checkouts = $argv[1];
$manifest = json_decode(file_get_contents('composer.json'), true, flags: JSON_THROW_ON_ERROR);
$lock = json_decode(file_get_contents('composer.lock'), true, flags: JSON_THROW_ON_ERROR);
$required = ['mirror-and-mountain/meros-foundations', 'mirror-and-mountain/meros-framework'];
$repositories = [];

foreach (array_merge($lock['packages'], $lock['packages-dev']) as $package) {
    $name = $package['name'];
    if (!preg_match('~^mirror-and-mountain/(meros-[a-z0-9-]+)$~D', $name, $matches)) {
        continue;
    }

    $path = $checkouts . '/' . $matches[1];
    if (!file_exists($path) && !is_link($path) && !in_array($name, $required, true)) {
        continue;
    }

    if (!is_file($path . '/composer.json')) {
        fwrite(STDERR, "Expected a $name checkout with composer.json at $path. Check MEROS_CHECKOUTS_PATH in .devcontainer/.env.\n");
        exit(1);
    }

    $local = json_decode(file_get_contents($path . '/composer.json'), true, flags: JSON_THROW_ON_ERROR);
    if (($local['name'] ?? null) !== $name) {
        fwrite(STDERR, "Expected the Composer package name $name in $path/composer.json.\n");
        exit(1);
    }

    $repositories[$name] = [
        'type' => 'path',
        'url' => $path,
        'options' => ['symlink' => true, 'versions' => [$name => $package['version']]],
    ];
}

if (array_diff($required, array_keys($repositories))) {
    fwrite(STDERR, "composer.lock must include meros-foundations and meros-framework.\n");
    exit(1);
}

$manifest['repositories'] = array_merge(array_values($repositories), $manifest['repositories'] ?? []);
$json = json_encode($manifest, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR);
if (file_put_contents('.composer.devcontainer.json', $json . PHP_EOL) === false) {
    exit(1);
}

echo implode(' ', array_keys($repositories)), PHP_EOL;
