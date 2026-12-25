# Tune Your Audio Stack

This is the documentation project for several forked audio applications and is based on
[Hextra](https://github.com/imfing/hextra)

## Deployment

### GitHub Pages

A GitHub Actions workflow is provided in [`.github/workflows/pages.yaml`](./.github/workflows/pages.yaml) to [publish to GitHub Pages](https://github.blog/changelog/2022-07-27-github-pages-custom-github-actions-workflows-beta/) for free. 

For details, see [Publishing with a custom GitHub Actions workflow](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site#publishing-with-a-custom-github-actions-workflow).

Note: in the settings, make sure to set the Pages deployment source to **GitHub Actions**:

<img src="https://github.com/imfing/hextra-starter-template/assets/5097752/99676430-884e-42ab-b901-f6534a0d6eee" width=600 />

[Run the workflow manually](https://docs.github.com/en/actions/using-workflows/manually-running-a-workflow) if it's not triggered automatically.

Homepage feature-card links use a leading `/` so the local Hextra shortcode override resolves them against Hugo's configured base URL, including its subdirectory.

## Local Development

Pre-requisites: [Hugo](https://gohugo.io/getting-started/installing/), [Go](https://golang.org/doc/install) and [Git](https://git-scm.com)

```shell
# Clone the repo
git clone https://github.com/imfing/hextra-starter-template.git

# Change directory
cd hextra-starter-template

# Start the server
hugo mod tidy
hugo server --logLevel debug --disableFastRender -p 1313
```

### Update theme

```shell
hugo mod get -u
hugo mod tidy
```

See [Update modules](https://gohugo.io/hugo-modules/use-modules/#update-modules) for more details.

### Regenerate external includes

Use the root script to update pinned include modules and rebuild the site:

```shell
./regenerate-includes.sh
```

By default it resolves include modules from the `develop` branch. You can override that via argument or environment variable:

```shell
./regenerate-includes.sh main
HUGO_MODULE_REF=main ./regenerate-includes.sh
```

### Mermaid diagram expansion

Mermaid diagrams include an expand button (`⤢`) in the top-right corner. Click it to open the diagram in a fullscreen modal, and click the expanded diagram (or anywhere in the overlay) to close it.

### PRs

```bash
gh pr create --repo ibiscum/tune-your-audio-stack --base main --head develop
```