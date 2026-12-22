---
name: Titan Elite
colors:
  surface: '#111317'
  surface-dim: '#111317'
  surface-bright: '#37393e'
  surface-container-lowest: '#0c0e12'
  surface-container-low: '#1a1c20'
  surface-container: '#1e2024'
  surface-container-high: '#282a2e'
  surface-container-highest: '#333539'
  on-surface: '#e2e2e8'
  on-surface-variant: '#d1c5b4'
  inverse-surface: '#e2e2e8'
  inverse-on-surface: '#2f3035'
  outline: '#9a8f80'
  outline-variant: '#4e4639'
  surface-tint: '#e9c176'
  primary: '#e9c176'
  on-primary: '#412d00'
  primary-container: '#c5a059'
  on-primary-container: '#4e3700'
  inverse-primary: '#775a19'
  secondary: '#c4c6d0'
  on-secondary: '#2d3038'
  secondary-container: '#44474f'
  on-secondary-container: '#b3b5be'
  tertiary: '#c3c6d2'
  on-tertiary: '#2c3039'
  tertiary-container: '#a2a5b0'
  on-tertiary-container: '#373b44'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#ffdea5'
  primary-fixed-dim: '#e9c176'
  on-primary-fixed: '#261900'
  on-primary-fixed-variant: '#5d4201'
  secondary-fixed: '#e0e2ec'
  secondary-fixed-dim: '#c4c6d0'
  on-secondary-fixed: '#191c22'
  on-secondary-fixed-variant: '#44474f'
  tertiary-fixed: '#dfe2ee'
  tertiary-fixed-dim: '#c3c6d2'
  on-tertiary-fixed: '#181c24'
  on-tertiary-fixed-variant: '#434750'
  background: '#111317'
  on-background: '#e2e2e8'
  surface-variant: '#333539'
typography:
  display-lg:
    fontFamily: Sora
    fontSize: 48px
    fontWeight: '600'
    lineHeight: '1.1'
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: Sora
    fontSize: 32px
    fontWeight: '600'
    lineHeight: '1.2'
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Sora
    fontSize: 24px
    fontWeight: '500'
    lineHeight: '1.3'
    letterSpacing: -0.01em
  body-lg:
    fontFamily: Sora
    fontSize: 18px
    fontWeight: '400'
    lineHeight: '1.6'
    letterSpacing: '0'
  body-md:
    fontFamily: Sora
    fontSize: 16px
    fontWeight: '400'
    lineHeight: '1.5'
    letterSpacing: '0'
  label-caps:
    fontFamily: Sora
    fontSize: 12px
    fontWeight: '600'
    lineHeight: '1.2'
    letterSpacing: 0.1em
  data-point:
    fontFamily: Sora
    fontSize: 20px
    fontWeight: '700'
    lineHeight: '1'
    letterSpacing: -0.02em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  unit: 4px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 40px
  gutter: 16px
  margin-mobile: 20px
  margin-desktop: 64px
---

## Brand & Style

The design system embodies "Athletic Opulence"—a fusion of high-performance data and ultra-luxury hospitality. It is designed for an elite demographic that values discretion, precision, and architectural elegance. The visual language moves away from the aggressive, high-energy aesthetics typical of fitness apps, instead favoring a "Quiet Luxury" approach that feels more like a private wealth management tool or a high-end automotive interface.

The design style is **Minimalist with Tactile Accents**. It utilizes a deep, matte foundation to create a focused, low-eye-strain environment. Information density is high but meticulously organized, using subtle tonal shifts rather than heavy borders to define hierarchy. The emotional response should be one of calm authority, exclusivity, and rigorous sophistication.

## Colors

The palette is anchored by a **Deep Matte Graphite (#101216)** canvas, providing a sophisticated alternative to pure black. This base creates a sense of infinite depth. 

- **Primary:** **Brushed Champagne Gold (#C5A059)** is used sparingly for critical actions, achievement highlights, and premium status indicators. It must never be used for large surfaces; it is a "light-catching" accent only.
- **Secondary/Surface:** **Soft Gray (#1A1D24)** defines the card containers and interactive regions, creating a subtle lift from the background.
- **Typography:** An elegant **Off-White (#F4F4F4)** ensures high readability without the harshness of #FFFFFF, while muted grays handle secondary metadata.

## Typography

**Sora** is the sole typeface for this design system. Its geometric clarity and wide aperture lend it a technical yet premium feel. 

- **Headlines:** Use tighter letter spacing and Semi-Bold weights to command attention.
- **Data Visualization:** Performance metrics should use the `data-point` style, emphasizing numerical clarity.
- **Labels:** Small caps with increased tracking are used for categories and metadata (e.g., "HEART RATE", "SESSION TIME") to evoke a technical, engineered aesthetic.
- **Body:** Standard body text maintains a generous line height for maximum legibility during physical activity.

## Layout & Spacing

This design system employs a **Fluid Grid** model with a strict 4px baseline rhythm. 

- **Desktop:** 12-column grid with wide 64px external margins to create a "gallery" feel for data dashboards.
- **Mobile:** 4-column grid with 20px margins. 
- **Rhythm:** Vertical spacing should favor large gaps (xl/40px) between major sections to emphasize the minimalist aesthetic. Inside cards, use compact spacing (sm/8px) to keep data-rich elements cohesive.
- **Alignment:** Content is generally left-aligned to mirror editorial layouts, though key performance metrics may be centered within their specific modules.

## Elevation & Depth

Hierarchy is achieved through **Tonal Layering** rather than traditional drop shadows. 

- **Level 0 (Base):** Matte Graphite (#101216).
- **Level 1 (Cards):** Soft Gray (#1A1D24). No shadow, or a very faint 10% black diffusion for subtle separation.
- **Level 2 (Modals/Popovers):** A slightly lighter gray (#2A2E37) with a refined 1px stroke in a muted gold (15% opacity) to signify the highest level of the Z-axis.
- **Interactive States:** Buttons and input fields use a subtle inner glow or a change in background luminance rather than "lifting" off the page.

## Shapes

The shape language is **Soft-Geometric**. By utilizing `rounded-sm` (0.25rem/4px) as the primary radius, the UI maintains a structured, architectural precision while removing the "danger" of sharp corners.

- **Primary Elements:** 4px radius (Buttons, Input fields, Chips).
- **Containers:** 8px radius (`rounded-lg`) for larger dashboard cards to provide a clear frame for content.
- **Iconography:** Use linear, 2px stroke icons with slightly rounded terminals to match the font's geometry.

## Components

- **Buttons:** Primary buttons feature a solid Champagne Gold background with black text. Secondary buttons use a transparent background with a 1px Gold stroke. All buttons use the `label-caps` typography style.
- **Data Cards:** These are the core of the system. They feature a #1A1D24 background, a 1px border of #2A2E37, and use "Data-Point" typography for primary metrics.
- **Input Fields:** Minimalist design with only a bottom border (1px #2A2E37) that transitions to Champagne Gold on focus.
- **Progress Indicators:** Use thin (2px) tracks. The background track is #2A2E37, and the active progress is Champagne Gold.
- **Chips/Badges:** Small, `rounded-sm` containers with low-opacity Gold backgrounds (10%) and solid Gold text for status indicators (e.g., "COMPLETED", "ELITE STATUS").
- **Graphs:** Use monochromatic lines (Off-White) with a subtle Gold gradient fill under the curve to maintain the "Data-Rich" luxury feel.