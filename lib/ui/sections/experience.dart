import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:gabriel_moro_site/ui/components/section_heading.dart';
import 'package:gabriel_moro_site/ui/components/text_link.dart';
import 'package:gabriel_moro_site/domain/models/site_content.dart';

class ExperienceSection extends StatelessComponent {
  const ExperienceSection({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    final experience = content.experience;

    return section(classes: 'section', id: 'experience', [
      div(classes: 'container', [
        SectionHeading(
          eyebrow: experience.eyebrow,
          title: experience.heading,
          lede: experience.lede,
        ),
        // The content lists roles newest first, so the first entry is the
        // current role and gets the filled timeline node.
        ol(classes: 'timeline', [
          for (var index = 0; index < experience.roles.length; index++)
            li(
              classes: index == 0 ? 'timeline-entry timeline-entry--current' : 'timeline-entry',
              [
                span(
                  classes: 'timeline-node',
                  attributes: const {'aria-hidden': 'true'},
                  [],
                ),
                div(classes: 'timeline-body', [
                  p(classes: 'timeline-period', [.text(experience.roles[index].period)]),
                  p(classes: 'timeline-company', [.text(experience.roles[index].company)]),
                  h3(classes: 'timeline-title', [.text(experience.roles[index].title)]),
                  ul(classes: 'bullet-list', [
                    for (final bullet in experience.roles[index].bullets) li([.text(bullet)]),
                  ]),
                ]),
              ],
            ),
        ]),
        p(classes: 'section-foot', [
          TextLink(experience.linkLabel, href: page.content.links.linkedInUrl),
        ]),
      ]),
    ]);
  }
}
