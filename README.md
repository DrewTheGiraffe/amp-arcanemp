# AMP-native ArcaneMP server

This repository packages the official ArcaneMP dedicated-server runtime inside
CubeCoders' AMP application image and provides an AMP Generic Module template.
AMP/ADS remains responsible for the container, console, lifecycle, resource
limits, port allocation, and persistent `/AMP` data.

The image pipeline publishes:

- `ghcr.io/drewthegiraffe/amp-arcanemp:<version>` for immutable deployments.
- `ghcr.io/drewthegiraffe/amp-arcanemp:candidate` as the newest successfully
  built release. Updating a running AMP instance is still a manual action.

## Repository contents

- `Dockerfile` builds from the matching official ArcaneMP image and the current
  `cubecoders/ampbase:debian` image.
- `ampstart-arcanemp.sh` links ArcaneMP's executable-relative resource paths to
  persistent `/AMP` storage, and `arcanemp-amp-launcher` starts the runtime
  without replacing AMP's own entrypoint.
- `GenericModule.kvp` and the `arcanemp*.json` files form the AMP application
  template.
- `manifest.json` makes the repository usable as an ADS configuration source.
- `.github/workflows/check-updates.yml` discovers new stable upstream tags each
  day and calls the reusable build workflow when a version is missing.
- `.github/workflows/build.yml` validates, builds, and publishes a requested
  version plus the moving `candidate` tag.

## First image build

1. Push this repository to GitHub.
2. In **Settings → Actions → General → Workflow permissions**, allow GitHub
   Actions to read and write repository content and packages.
3. Open **Actions → Build AMP ArcaneMP image → Run workflow** and enter a stable
   upstream version, such as `1.17.4`.
4. Wait for both the versioned and `candidate` tags to appear under the
   repository's Packages section.
5. Make the GHCR package public, or configure the Docker daemon used by AMP with
   credentials that can pull the private package. Public is simplest because
   this image contains no private configuration or server data.

The scheduled release check builds new images but does not restart or modify a
running AMP instance.

## Register the template in ADS

The container package is public, but this source repository may remain private.
For a private repository, copy the repository contents on the ADS host to:

```text
/__VDS__ADS01/Plugins/ADSModule/DeploymentTemplates/LOCAL-ArcaneMP-main/
```

The folder name must start with `LOCAL-` and end with `-main`. Restart ADS or
refresh its configuration repositories after copying the files.

If this repository is public, it can instead be added under
**Configuration → Instance Deployment → Configuration Repositories** using:

```text
DrewTheGiraffe/amp-arcanemp:main
```

Fetch the latest configuration repositories and refresh the browser.

Then deploy the instance:

1. Create an instance and select **ArcaneMP Dedicated Server**.
2. Ensure **Run in Docker Container** is enabled.
3. Allocate one port using protocol **Both** (the default is `27015`).
4. Run **Update** once. This creates the persistent application directories.
5. Start the instance once. ArcaneMP creates `server.json` on first start if it
   does not already exist.
6. Stop the instance, refresh its configuration, and set the server options.

The application files live under the instance's persistent storage:

```text
/AMP/arcanemp/
├── server.json
├── resources/
├── data/
├── logs/
└── .packages/
```

Install Foundations or another game mode under `resources/`; the official
ArcaneMP image intentionally contains no resources.

## Configure the server

The AMP template maps the common top-level `server.json` values, including the
player limit, masterlist token, join password, package secret, and optional CDN
URL. AMP supplies the selected bind address and port on the command line so its
network allocation always wins.

For settings not exposed in the AMP UI, edit `/AMP/arcanemp/server.json`
directly. Keep secrets out of this repository and workflow logs.

Both TCP and UDP must be published and allowed through the host, cloud firewall,
and NAT/router for the allocated game port. TCP serves resources and the
information API; UDP carries game traffic.

## Manual production updates and rollback

The template defaults to the moving `candidate` tag. A deliberate production
update is:

1. Review the GitHub Actions build for the new version.
2. Back up the entire `/AMP/arcanemp` directory and any Foundations database.
3. Prefer changing `Meta.SpecificDockerImage` in your deployed template to the
   exact versioned tag, for example
   `ghcr.io/drewthegiraffe/amp-arcanemp:1.17.4`.
4. Stop the instance and have ADS recreate/redeploy its application container.
5. Start it, check the console for `Server successfully started`, and test a
   client connection before reopening it publicly.

To roll back the runtime, redeploy the prior versioned image. If an update also
migrated application or Foundations data, restore its matching backup; database
migrations may not be reversible.

## Local validation

Build the same image locally with:

```bash
docker build --build-arg ARCANEMP_VERSION=1.17.4 \
  -t amp-arcanemp:test .
```

The Docker build fails when the upstream runtime is missing, contains an
unexpected number of `libnode.so.*` files, or has unresolved native-library
dependencies. The ArcaneMP library soname is intentionally not hard-coded so a
new upstream version cannot silently pair its executable with an older Node
runtime.

## Operational notes

- Linux x86-64 is required.
- The container must be created by AMP/ADS; running it directly does not provide
  AMP's `/AMP` mount or required environment.
- If an older CPU exits with an invariant-TSC error, add
  `TRACY_NO_INVARIANT_CHECK=1` to the application environment.
- Do not overwrite `LD_LIBRARY_PATH`; the bundled server requires its matching
  `/opt/arcanemp/libnode.so.*`.
