import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:gabriel_moro_site/domain/models/site_content.dart';

/// Compact site header: brand mark, wordmark, tagline and the tab bar.
class SiteHeader extends StatelessComponent {
  const SiteHeader({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;

    return header(classes: 'masthead', [
      div(classes: 'container masthead-inner', [
        div(classes: 'masthead-brand', [
          img(
            src: '${page.assetPrefix}assets/brand-mark.svg',
            alt: '',
            width: 64,
            height: 64,
            classes: 'brand-mark',
            loading: MediaLoading.eager,
            attributes: const {'aria-hidden': 'true', 'decoding': 'async'},
          ),
          div(classes: 'masthead-copy', [
            h1(classes: 'masthead-title', [
              a(
                href: page.homeHref,
                attributes: {'aria-label': content.homeLabel},
                [.text(content.siteTitle)],
              ),
            ]),
            p(classes: 'masthead-tagline', [.text(content.tagline)]),
          ]),
        ]),
        nav(
          classes: 'masthead-tabs',
          attributes: {'aria-label': content.navAriaLabel},
          [
            div(classes: 'masthead-tabs-inner', [
              for (final item in page.nav)
                a(
                  href: item.href,
                  classes: item.current ? 'tab tab--active' : 'tab',
                  attributes: item.current ? const {'aria-current': 'page'} : null,
                  [.text(item.label)],
                ),
              a(
                href: page.switchHref,
                classes: 'tab tab--lang',
                attributes: {
                  'aria-label': content.switchAriaLabel,
                  'hreflang': content.switchHrefLang,
                  'lang': content.switchHrefLang,
                },
                [.text(content.switchLabel)],
              ),
            ]),
          ],
        ),
      ]),
    ]);
  }
}
