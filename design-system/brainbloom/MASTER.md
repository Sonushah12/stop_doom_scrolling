# BrainBloom mobile design system

## Research and choice

Used UI/UX Pro Max's wellness/mobile design-system search and Flutter implementation search. The organic wellness style, restrained motion and rounded surfaces fit. Its generated landing-page/testimonials pattern and gray palette do not fit this native habit app, so they are not applied. The build guide's indigo/mint direction is used with tested semantic text colors.

## Tokens

Dark: background #17142F, card #25213E, raised #302A4B, mint #8AE6BD, lavender #C3B5FA, primary text #FFF8EE, secondary text #BBB4CE, coral #FF9DAB.
Light: background #F7F5F0, card #FFFFFF, primary #226E51, secondary #695298, text #25213E, secondary text #635C73.
Rounded headings and text use locally bundled Nunito (OFL license under assets/fonts). Type sizes 12/14/16/17/22/28/38; timers use tabular figures. 24dp gutters, 8/12/16/24 spacing, 24dp card corners, 18dp button corners. Controls respect platform Material/adaptive conventions.

## Product flows

Six-step onboarding -> optional permissions -> select apps -> garden. Four primary destinations: Garden, Focus, Plans, Insights. Settings and collection are secondary routes. No forced paywall and no fake data. Show native permission disclosure before entering system settings.

Primary action: start focus, begin focus, create routine, or save a choice. Secondary destructive actions have confirmation. Native blocker: 10-second breathing pause -> purpose check -> intentional sentence or non-cognitive breathing alternative; strict mode retains emergency access.

## Motion and accessibility

Companion animation is isolated in RepaintBoundary. It respects system reduced motion, app preference and TickerMode. Timer ticks only on the active focus screen; app state is not rebuilt each second. Scrollable content, constrained tablet width, adaptive navigation rail, labels on icon controls and semantic descriptions for charts/companion. Preserve text scaling. Never clamp Dynamic Type or show invented usage numbers.

## Native verification

Review 375dp portrait, phone landscape, tablet, text scale 2.0, both themes, reduced motion. Check physical RMX1911 for startup, navigation, selection, usage permissions, accessibility blocking, background focus deadlines, emergency access and export.
