# Nebla catalog

The list of operating systems that [Nebla](https://nebla.dev) panels show in the OS store. Panels download it once a day from
`https://catalog.nebla.dev/v1/os.json` and check its signature before they use it.

A second list, `https://catalog.nebla.dev/v1/apps.json`, holds the one-click apps for new servers. It works the same way.

The OS list doesn't contain images or checksums. For each system it says where the distro publishes its cloud images and how to
recognise the right file. The panel reads the current checksum from the distro, and Proxmox verifies the download.

## Changing the OS list

Edit `os.json` and open a pull request. The check validates the list and looks up the image of every active
entry on its distro's site.

- An entry is never deleted. Set `"retired": true` instead, so that panels can still clean up after it.
- An entry's `key` and `format` never change.
- URLs are `https`, the checksum is `sha256` or `sha512`, and the image is `qcow2` or `raw`.
- Patterns start with `^` and end with `$`.
- Leave `serial` and `published_at` alone. They are set when the list is published.

A new system also has to pass a test on a real Proxmox server before it is merged: build, log in with an SSH key, network,
disk size, shutdown, rebuild and delete.

## Changing an app

Each app is two files in `apps`: `<key>.json` describes it and `<key>.sh` installs it. `validate.sh` packs them into one list.

**Scripts run as root on members' servers.** Read every changed line, and everything a script downloads and runs.

- The script starts with `#!/bin/bash`, is at most 32 KiB and is safe to run again after it failed halfway.
- It runs once, after cloud-init, as `nebla-app.service`. An app with a `username` gets its password in `NEBLA_APP_PASSWORD`.
- The password must not reach a log. The system journal keeps the command line of anything that prints to it.
- Nobody but the member may be able to claim the app: the admin account exists before the app is reachable.
- Web apps answer on HTTPS, on the `port` in the JSON file.
- An app is never deleted. Set `"retired": true`, and new servers can't pick it any more.
- Servers use the new script from their next rebuild. A running server doesn't change.

A new or changed app also has to pass `TestApps` in the main Nebla repo on a real Proxmox server before it is merged. Copy the
files to `internal/apps/catalog` there to run it.

## Publishing

Merging a change to `os.json` or `apps` starts the Publish workflow. It waits for a maintainer to approve it, then signs both lists and
pushes the signed files to the `published` branch. Only the signing step is given the key. If `main` has moved on in the
meantime, the run is refused, and you start Publish again from the Actions tab.

Coolify builds `published` with the files from [`deploy`](deploy) and serves it at `catalog.nebla.dev`. The run fails if the new
list isn't online within 10 minutes. The list is signed before it gets there, so panels refuse one that was changed on the
server. Don't commit to `published` by hand.

A change to `deploy` goes online with the next publish, so start Publish from the Actions tab after merging one, such as an nginx
update.

Publishing first compares the new lists with those online. If the server is down, bring it back in Coolify first, by redeploying
or rolling back the `os-catalog` app.

The scripts, workflows and tool version in this repo run in the same job as the signing step. Review changes to them, including
Dependabot's, as carefully as a change to the list.

GitHub turns off scheduled workflows after 60 days without activity in a repo. If the weekly check has stopped, turn it on again
in the Actions tab.

To check the published OS list yourself, run this in a checkout of this repo:

```sh
dir=$(mktemp -d)
curl -fsS --fail-early --output-dir "$dir" -O https://catalog.nebla.dev/v1/os.json -O https://catalog.nebla.dev/v1/os.json.sig
go run github.com/nebla-cloud/nebla/cmd/nebla-oscatalog@149b01b89d26fb05412f2eadb5e21c5e2cc4a4f4 \
  verify -key "$(cat active.pub)" "$dir/os.json" "$dir/os.json.sig"
```

`active.pub` is the key in use. `spare.pub` is a second key that panels also trust, in case the first one has to be replaced.

## If the active key leaks

1. In the `publish` environment, replace the secret `NEBLA_CATALOG_KEY` with the spare key. In this repo, swap the contents of
   `active.pub` and `spare.pub`, so the list that is still online passes the check. Then publish. Panels take this list over any
   list signed with the old key, whatever its serial.
2. From then on, sign every list with the spare key. Panels that have saved a list signed with it refuse the old key.
3. Make a new spare key and put its public key in `spare.pub`. Release a Nebla version whose `ListKeys` are the old spare first
   and the new spare second. A new key must never go before the spare, or panels refuse its lists.
4. Tell owners to remove or update templates they added while the old key was in use. Panels don't delete them.

## License

[AGPL-3.0](LICENSE), like Nebla itself.
