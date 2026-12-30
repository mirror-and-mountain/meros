# Meros

A block-based WordPress starter theme powered by Meros Framework and Foundations.

```sh
composer create-project mirror-and-mountain/meros <YourThemeName>
```

From the project directory on your host, run the setup script before opening
either Dev Container:

```sh
./.devcontainer/setup.sh
```

Answer **no** to copy the committed `.devcontainer/.env.example` as-is, or
**yes** to customise its settings. Press Enter at a setting to keep the example
value. The script asks before replacing an existing `.devcontainer/.env`, and
does not rewrite the theme stylesheet or Dev Container JSON. If you change
`WP_PORT`, set `SITE_URL` to the corresponding URL.

The standalone Dev Container uses ServerSideUp PHP 8.4 with MariaDB. Its
WordPress database service is named `wordpress-db`. When upgrading an existing
project, update `DB_HOST` in `.devcontainer/.env` from `db` to `wordpress-db`
and rebuild the Dev Container. Also update `DB_HOST` in any retained
`wp-config.php`.

### Develop Meros packages from sibling checkouts

Clone `meros-foundations` and `meros-framework` next to `meros`, and clone
any other Meros packages you want to edit there too (`meros-blocks`, `meros-crm`,
`meros-email-connectors`, `meros-portal`, etc.). When customising setup, enter
the absolute path to their common parent for `MEROS_CHECKOUTS_PATH`, or set it
later in `.devcontainer/.env`:

```dotenv
MEROS_CHECKOUTS_PATH=/absolute/path/to/your/checkouts
```

In VS Code, choose **Dev Containers: Reopen in Container** and select
**MEROS - Local Packages**. Stop the regular Meros container before switching
configurations; they use the same service names and ports.

The parent is mounted read-write at `/workspaces/meros-checkouts`, so use a
directory whose contents you are comfortable exposing to the container. Open
individual package folders from there in VS Code. Composer symlinks sibling
checkouts for Meros packages listed in `composer.lock`, using their locked
versions for dependency resolution. If an optional checkout is absent, Composer
installs it normally; adding a checkout does not add a new Composer dependency.

This configuration uses a separate vendor volume and ignored Composer manifest
and lock files. It does not modify the host `vendor/` or the committed Composer
files. After adding or removing checkouts, or changing their Composer metadata,
rerun `sh .devcontainer/local-packages/setup.sh` inside the container. For
autoload-only changes, run `COMPOSER=.composer.devcontainer.json composer dump-autoload`
from the theme directory.

### Beta release preparation

Meros dependency constraints use `^1.0@beta`, with beta minimum stability and
`prefer-stable` enabled. This accepts `v1.0.0-beta.1` and later compatible 1.x
releases. The workspace test runner assigns local path packages a synthetic
`1.0.0-beta.1` version; this does not create or publish Git tags.

Existing lock files still reference the previous releases. Refresh them when
the new beta releases are available on Packagist; do not expect a fresh remote
dependency resolution to succeed during the tag reset.

## Web server protection

The theme's `.htaccess` blocks access to environment files, hidden files,
internal directories, and common configuration and backup files. It also
disables directory listings. It requires Apache 2.4, `mod_rewrite`, and
`AllowOverride` permissions for `AuthConfig`, `FileInfo`, and `Options`.
Ensure the file is included in deployments and test the rules on the server.

Other web servers, including Nginx, do not read `.htaccess` and need equivalent
server-level rules. The `vendor` directory remains accessible because framework
and package assets may be served from it; avoid deploying development
dependencies and restrict other non-public files at the server level.

## Documentation

- [Theme development and getting started](https://github.com/mirror-and-mountain/meros-docs/blob/main/theme/README.md)
- [Framework guides](https://github.com/mirror-and-mountain/meros-docs/blob/main/framework/README.md)
- [First-party packages](https://github.com/mirror-and-mountain/meros-docs/blob/main/packages/README.md)
- [Testing for theme developers](https://github.com/mirror-and-mountain/meros-docs/blob/main/framework/testing/theme-developers.md)

Detailed documentation is maintained in [meros-docs](https://github.com/mirror-and-mountain/meros-docs).

## Testing before a pull request or deployment

Run the project regression suites and applicable isolated registration checks:

```sh
bash .devcontainer/test.sh unit
bash .devcontainer/test.sh integration
wp meros:test settings --all --provider=theme
```

Use `wp meros:test postTypes --all --provider=theme` when your theme defines post
types. Feature checks require the dedicated WordPress test environment variables;
they do not use the live site's database. See the
[testing workflow](https://github.com/mirror-and-mountain/meros-docs/blob/main/framework/testing/README.md)
for setup, package scopes, CI and staging checks.

## License

MIT. Published WordPress themes must also follow
[WordPress's licensing guidelines](https://developer.wordpress.org/themes/releasing-your-theme/).
