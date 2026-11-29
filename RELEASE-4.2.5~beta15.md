# Shrubify 4.2.5~beta15

- Hide the bottom scroll-edge effect where an iPad feed meets the glass tab bar. The top edge and native behavior when glass is off are preserved.
- Fix the reported launch crash by keeping Spotify's hidden Home banner attached while its presenter installs layout constraints.
- Schedule bar appearance changes after native layout callbacks, let UIKit position its own tabs, and preserve native visual-effect views that host controls.
