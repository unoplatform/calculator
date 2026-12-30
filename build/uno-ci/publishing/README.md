# Publishing

A successful build of `uno` in the `Calculator CI` pipeline publishes in two stages. `.vsts-ci.yml` checks that pipeline name, so change it there too if you rename the pipeline.

1. **Upload** sends the packages to testing or draft tracks and deploys the staging website.
2. **Release** waits for one approval on the `Uno Calculator Production` environment. It then releases the same packages and deploys the production website.

| Target | Upload | Release |
|---|---|---|
| Google Play | Internal track | Promoted to production |
| App Store, iOS and macOS | TestFlight | Submitted for review, public once Apple approves |
| Snap Store | `edge` | `stable` |
| Microsoft Store | Draft submission | Submitted for certification |
| Flathub | Pull request on [the Flathub manifest](https://github.com/flathub/uno.platform.uno-calculator) | Pull request merged |
| Website | Staging environment | Production |

The parameters at the top of `.vsts-ci.yml` turn each target on or off. Flathub also needs the Snap Store, because its package is built from our snap.

- **Failed upload:** that target is skipped in Release, and the others continue.
- **Several builds waiting:** approve the newest and reject the others. A build stops before it changes anything once the release of a newer one has started, even if that release failed. To release the older build anyway, remove the `released` tag from the newer one. Newer means a higher build id, whatever the commit.
- **App Store:** wait until App Store Connect has processed the build before you approve, or rerun the failed job later. A new release replaces one that still waits for review.
- **Flathub:** wait until the checks on the pull request have passed, or rerun the failed job later.

## Azure DevOps setup

Finish these steps for every target that is on before the first build of `uno`, because Azure DevOps refuses the whole build when an environment, service connection or variable group is missing. Disable the classic `Uno Calculator` release at the same time, because it also publishes builds of `uno`.

1. Create the environments `Uno Calculator Staging` and `Uno Calculator Production`. Add an approval check to Production, because nothing else holds back a release. Add an exclusive lock check to it too, so that two releases never overlap.
2. Create the service connection `Uno Calculator App Store Connect`, with an App Store Connect API key that has the App Manager role. Google Play uses the existing `Uno Platform Google Play`.
3. Create a variable group, with secret variables, for each target that is on:

| Variable group | Variables |
|---|---|
| `Uno Calculator Website` | `SWA_DEPLOYMENT_TOKEN`: the deployment token of the Azure Static Web App |
| `Uno Calculator Snap Store` | `SNAPCRAFT_STORE_CREDENTIALS`: the output of `snapcraft export-login --snaps=uno-calculator --acls=package_access,package_push,package_update,package_release -` |
| `Uno Calculator Microsoft Store` | `MSSTORE_PRODUCT_ID`, and `PARTNER_CENTER_TENANT_ID`, `PARTNER_CENTER_SELLER_ID`, `PARTNER_CENTER_CLIENT_ID` and `PARTNER_CENTER_CLIENT_SECRET` of an Entra app with the Manager role in Partner Center |
| `Uno Calculator Flathub` | `FLATHUB_GITHUB_TOKEN`: a token of a bot account that can only write to the manifest repository |

4. Add a branch control check that allows only `refs/heads/uno` to both environments, both service connections and every variable group. If other pipelines use the Google Play connection, allow their release branches there too. Without it, a changed copy of this YAML on another branch can use them.
5. Allow only the `Calculator CI` pipeline to use the variable groups and the App Store connection, and only the pipelines that need it to use the Google Play connection.

Create the first Microsoft Store submission and the first macOS App Store version by hand, with their listings. The pipeline can only update them.

## Each release

- Raise `next-version` in `gitversion.yml` once a version is public. Apple rejects uploads for a version that is already released.
- Update `build/store/appstore-metadata/en-US/release_notes.txt`, which Apple shows as "What's New".
