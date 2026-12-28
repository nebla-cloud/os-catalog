# Nebla OS catalog

The list of operating systems that [Nebla](https://nebla.dev) panels show in the OS store. Panels download it once a day from
`https://catalog.nebla.dev/v1/os.json` and check its signature before they use it.

The list doesn't contain images or checksums. For each system it says where the distro publishes its cloud images and how to
recognise the right file. The panel reads the current checksum from the distro, and Proxmox verifies the download.

## Changing the list

Edit `os.json` and open a pull request. The check validates the list and looks up the image of every active
entry on its distro's site.

- An entry is never deleted. Set `"retired": true` instead, so that panels can still clean up after it.
- An entry's `key` and `format` never change.
- URLs are `https`, the checksum is `sha256` or `sha512`, and the image is `qcow2` or `raw`.
- Patterns start with `^` and end with `$`.
- Leave `serial` and `published_at` alone. They are set when the list is published.

A new system also has to pass a test on a real Proxmox server before it is merged: build, log in with an SSH key, network,
disk size, shutdown, rebuild and delete.

## Publishing

Merging a change to `os.json` starts the Publish workflow. It waits for a maintainer to approve it, then signs the list and
publishes it. Only the signing step is given the key. If `main` has moved on in the meantime, the run is refused, and you start
Publish again from the Actions tab.

The scripts, workflows and tool version in this repo run in the same job as the signing step. Review changes to them, including
Dependabot's, as carefully as a change to the list.

GitHub turns off scheduled workflows after 60 days without activity in a repo. If the weekly check has stopped, turn it on again
in the Actions tab.

To check the published list yourself, run this in a checkout of this repo:

```sh
dir=$(mktemp -d)
curl -fsS --fail-early --output-dir "$dir" -O https://catalog.nebla.dev/v1/os.json -O https://catalog.nebla.dev/v1/os.json.sig
go run github.com/nebla-cloud/nebla/cmd/nebla-oscatalog@ae76d865ebf75a76df8b89bb6aaea636efa6706b \
  verify -key "$(cat active.pub)" "$dir/os.json" "$dir/os.json.sig"
```

`active.pub` is the key in use. `spare.pub` is a second key that panels also trust, in case the first one has to be replaced.

## License

[AGPL-3.0](LICENSE), like Nebla itself.
