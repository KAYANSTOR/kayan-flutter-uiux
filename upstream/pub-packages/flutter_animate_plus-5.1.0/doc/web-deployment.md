# Publishing the example on Cloudflare Pages

The [live demo](https://animate.hensell.dev/) is a static Flutter web build
published on Cloudflare Pages. Its configured project is `flutter-animate-plus`,
and its HTTPS custom domain is `animate.hensell.dev`.

## Verified deployment — 2026-09-10

Cloudflare's domain API reported the domain status, verification and validation
as active. The public HTTPS address opened successfully in the Codex In-app
Browser. About rendered correctly at 390×844 and exposed the real
[portfolio](https://hensell.dev) and [Ko-fi](https://ko-fi.com/hensell) destinations.
All five sections were navigated in that first public deployment; desktop Visual
showed its icons and effects correctly, and the fresh browser console had no
warnings or errors.

A subsequent recipe-only layout correction centered the Spring scale and
Selection scale cards so scaling no longer clipped their text at the left edge.
The 12 recipe tests passed on both supported SDKs. A fresh **19.1-second** web
build produced 41 complete files in `build/web-demo-final` and was deployed to
the production domain. Chrome then confirmed both selected cards displayed
centered, complete text at the public custom URL. The earlier IAB session
still displayed previous content; cache or propagation was not isolated as the
cause. Its five-section checks are not attributed to this final deployment. The [validation report](release-validation.md#public-deployment-verification)
records the corresponding tests and build.

Command-line HTTP probes received 403/1010 responses. Public access was verified
in the browser; no successful CLI HTTP check or remote asset-hash comparison is
claimed. The library package was not published to pub.dev as part of this demo
deployment.

## Build and deploy

From `example/`, use the tested Flutter SDK and a Cloudflare account with access
to the Pages project:

```sh
flutter pub get
flutter analyze
flutter test
flutter build web --release --output build/web-demo
npx wrangler@4.131.0 login
npx wrangler@4.131.0 pages deploy build/web-demo --project-name flutter-animate-plus --branch main
```

The last command publishes the build. Review changes and the local demo before
running it. Only `build/web-demo` is uploaded; package sources, local plans and device
recordings are not part of the deployment. `wrangler.toml` contains no account
credentials. The production branch is `main`; use another `--branch` value for
a Pages preview deployment.

For first-time setup in another account, create a **Pages Direct Upload**
project named `flutter-animate-plus` through the Cloudflare dashboard before
running the deployment command. Use `main` as its production branch. The local
configuration targets Pages; a Workers static-assets project uses different
configuration.

This uses Direct Upload. It can also be deployed from CI with Wrangler, but
Cloudflare does not let an existing Direct Upload project switch to its Git
integration. See [Direct Upload](https://developers.cloudflare.com/pages/get-started/direct-upload/).

## Custom domain

In the Pages project, add `animate.hensell.dev` under **Custom domains**. Associate
the hostname with the project before creating its DNS record. Cloudflare can
configure the CNAME when the domain's zone is in the same account. For another
DNS provider, point the `animate` CNAME at the actual Pages project address.
Only this subdomain is needed; the portfolio at the root domain remains separate.

See [custom domains](https://developers.cloudflare.com/pages/configuration/custom-domains/).
Check that Cloudflare reports the custom domain as active, HTTPS succeeds, and
the page and its assets load from the custom address before announcing it.

## Verify the deployed build

- Open all five sections and the presence/spring examples.
- Open About and check the portfolio, Ko-fi, package and repository links.
- Check a narrow viewport, keyboard navigation, reduced motion and a reload.
- Check the browser console and requests for failed assets.

The web entry point and manifest use the project name and description. The
`_headers` file asks browsers to revalidate entry scripts on later visits so a
new deployment does not keep an old application shell. Cloudflare's normal
asset caching still applies to other files.

Use a previous successful deployment in the Cloudflare Pages dashboard to roll
back if a deployed regression is found. Do not describe the library version on
pub.dev as updated merely because the example was deployed.
