# ArcaneMP for CubeCoders AMP

A community-maintained AMP/ADS deployment template and container pipeline for
the [ArcaneMP dedicated server](https://arcane.mp/hosting).

This project lets AMP create and manage ArcaneMP as a normal containerized
instance. AMP remains responsible for the console, start and stop actions,
resource limits, networking, and persistent server data.

> [!IMPORTANT]
> This is an independent community project. It is not an official ArcaneMP or
> CubeCoders project and is not endorsed by either organization.

## What this repository does

- Provides an AMP Generic Module template for ArcaneMP.
- Builds an AMP-compatible image from the matching official ArcaneMP image.
- Preserves `server.json`, resources, logs, data, and package files under
  AMP's persistent `/AMP` storage.
- Detects new stable ArcaneMP image tags every day.
- Builds and smoke-tests missing releases automatically.
- Publishes immutable version tags and a moving `candidate` tag to GHCR.
- Leaves deployment of a new release to the server administrator.

Published images:

```text
ghcr.io/drewthegiraffe/amp-arcanemp:<version>
ghcr.io/drewthegiraffe/amp-arcanemp:candidate
```

The `candidate` tag points to the newest release that passed the automated
build and startup test. Updating a running AMP instance is never automatic.

## Requirements

- AMP with an ADS controller on Linux
- Docker or Podman instance support enabled in ADS
- An x86-64 host
- One available port published over both TCP and UDP

The application image is designed to be started by AMP. It is not a standalone
replacement for an AMP installation.

## Add the template to AMP

1. Sign in to the ADS controller.
2. Open **Configuration → Instance Deployment → Configuration Repositories**.
3. Add this configuration repository:

   ```text
   DrewTheGiraffe/amp-arcanemp:main
   ```

4. Select **Fetch Latest**.
5. Refresh the AMP web interface.

The **ArcaneMP Dedicated Server** template should now appear when creating an
instance.

### Local template installation

If the repository cannot be fetched from GitHub, copy these files into the ADS
deployment-template directory:

```text
/__VDS__ADS01/Plugins/ADSModule/DeploymentTemplates/LOCAL-ArcaneMP-main/
```

Required template files:

```text
manifest.json
GenericModule.kvp
arcanempconfig.json
arcanempmetaconfig.json
arcanempports.json
arcanempupdates.json
```

The directory name must begin with `LOCAL-` and end with `-main`. Restart ADS
or refresh its configuration repositories after copying the files.

## Create the ArcaneMP instance

1. Select **Create Instance** in ADS.
2. Choose **ArcaneMP Dedicated Server**.
3. Select the deployment target and datastore.
4. Ensure **Run in Docker Container** is enabled.
5. Allocate one server port using protocol **Both**. The default is `27015`.
6. Create the instance.
7. Run **Update** once to create the persistent directories.
8. Start the application once. ArcaneMP will generate `server.json`.
9. Stop the application and refresh its configuration page.
10. Configure the player limit, masterlist token, password, package secret, and
    optional download URL.

AMP passes its allocated bind address and port on the command line, so those
values take precedence over `server.json`.

## Persistent files

Server-owned files are stored inside the AMP instance:

```text
/AMP/arcanemp/
├── server.json
├── resources/
├── data/
├── logs/
└── .packages/
```

The official ArcaneMP image does not include a game mode. Install Foundations
or another compatible resource set under `resources/` before opening the server
to players.

Settings not exposed by the AMP template can be edited directly in
`/AMP/arcanemp/server.json`. Do not commit masterlist tokens, passwords,
database credentials, or other secrets to this repository.

## Networking

The selected server port must be reachable over both protocols:

- **UDP:** game traffic
- **TCP:** resource downloads and the server information API

Allow the port through the host and cloud firewalls. If the server is behind a
router, forward both TCP and UDP to the AMP host.

## Updating and rolling back

New upstream releases are built automatically but are not deployed
automatically.

Recommended production update procedure:

1. Review the completed GitHub Actions build.
2. Back up `/AMP/arcanemp` and any external Foundations database.
3. Stop the instance.
4. Redeploy or recreate the container so AMP pulls the updated image.
5. Start the server and confirm the console reports
   `Server successfully started`.
6. Test a matching client before reopening the server publicly.

For reproducible deployments, replace `candidate` in `GenericModule.kvp` with
a specific published version tag. Roll back by restoring the previous image tag
and its matching data or database backup. Application database migrations may
not be reversible.

## How the image works

The Dockerfile uses two build stages:

1. The requested official `ghcr.io/arcane-mp/arcanemp-server` release supplies
   the ArcaneMP executable, crash handler, and matching `libnode.so.*` runtime.
2. `cubecoders/ampbase:debian` supplies the AMP application-container runtime.

The build fails if native libraries are missing or the upstream runtime layout
is unexpected. The GitHub workflow then starts ArcaneMP as an unprivileged AMP
user and verifies its persistent paths before publishing the image.

Local build example:

```bash
docker build \
  --build-arg ARCANEMP_VERSION=1.17.4 \
  -t amp-arcanemp:test .
```

## License

The original work in this repository is licensed under the
[GNU General Public License v3.0](LICENSE). You may use, study, modify, and
redistribute it, including for commercial purposes, subject to the GPLv3 terms.
Distributed modified versions must preserve the applicable license notices and
make their corresponding source available under GPLv3.

ArcaneMP, CubeCoders AMP, their container images, names, logos, and bundled
third-party components remain subject to their respective owners' licenses and
terms. This repository's GPLv3 license does not relicense those upstream works.

## AI-assisted development disclosure

The initial implementation and documentation for this project were developed
with assistance from OpenAI's ChatGPT and Codex tools. The maintainer directed
the work, reviewed the resulting files, and validated the container and GitHub
Actions workflow before publication.

Contributors should review and test changes rather than assuming AI-generated
code or documentation is correct.
