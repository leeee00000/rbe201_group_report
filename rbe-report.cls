\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{rbe-report}
  [2026/09/05 v2.1 Dr. Zhouyan Qiu, School of Robotics, XJTLU]
\newif\ifRBEThesis
\DeclareOption{report}{\RBEThesisfalse}
\DeclareOption{thesis}{\RBEThesistrue}
\DeclareOption*{\ClassError{rbe-report}{Unknown option \CurrentOption}{Use report or thesis.}}
\ExecuteOptions{report}
\ProcessOptions\relax
\ifRBEThesis
  \LoadClass[12pt,a4paper,oneside,openany]{report}
\else
  \LoadClass[12pt,a4paper,oneside]{article}
\fi
% Use the actual Times New Roman family through XeLaTeX or LuaLaTeX.
% No font scaling is applied.
\RequirePackage[no-math]{fontspec}
\setmainfont{Times New Roman}
\RequirePackage[a4paper,left=30mm,right=25mm,top=25mm,bottom=25mm,headheight=14pt,headsep=24pt,footskip=36pt]{geometry}
\RequirePackage{graphicx,xcolor,amsmath,amssymb}
% Math letters and digits follow the text face; dedicated operators retain
% their mathematical glyphs and extensible construction.
\RequirePackage[italic]{mathastext}
\RequirePackage{setspace,booktabs,tabularx,array}
\RequirePackage{caption,subcaption,float,enumitem}
\RequirePackage{cite}
\renewcommand{\citepunct}{], [}
\renewcommand{\citedash}{]--[}
\RequirePackage{titlesec}
\RequirePackage{etoolbox}
\ifRBEThesis
\patchcmd{\l@chapter}{\vskip 1.0em \@plus\p@}{\vskip 12pt}{}{\ClassError{rbe-report}{Could not configure contents spacing}{Check the report class version.}}
\fi
\RequirePackage[hidelinks,bookmarksnumbered]{hyperref}
\definecolor{GuidanceGray}{HTML}{555555}
\setstretch{1.0}
\setlength{\parindent}{1em}
\setlength{\parskip}{0pt}
\setlength{\emergencystretch}{2em}
\clubpenalty=10000
\widowpenalty=10000
\ifRBEThesis
\titleformat{\chapter}[hang]{\normalfont\bfseries\fontsize{16}{20}\selectfont}{\chaptertitlename\ \thechapter}{12pt}{}
\titlespacing*{\chapter}{0pt}{0pt}{24pt}
\fi
% Additional layout spacing uses fixed multiples of 12 pt.
% Natural single-spaced baselines and font sizes are independent of this grid.
\titleformat{\section}{\normalfont\bfseries\fontsize{14}{17}\selectfont}{\thesection}{12pt}{}
\titleformat{\subsection}{\normalfont\bfseries}{\thesubsection}{12pt}{}
\titlespacing*{\section}{0pt}{24pt}{12pt}
\titlespacing*{\subsection}{0pt}{12pt}{12pt}
\titleformat{\subsubsection}{\normalfont\bfseries}{\thesubsubsection}{12pt}{}
\titlespacing*{\subsubsection}{0pt}{12pt}{12pt}
\ifRBEThesis
  \setcounter{secnumdepth}{2}\setcounter{tocdepth}{1}
\else
  \setcounter{secnumdepth}{3}\setcounter{tocdepth}{2}
\fi
\renewcommand{\contentsname}{Table of Contents}
\ifRBEThesis\renewcommand{\bibname}{References}\else\renewcommand{\refname}{References}\fi
% Shared captions; numbering is continuous in coursework and by chapter in theses.
\captionsetup{font={footnotesize,rm},labelfont=bf,textfont=normalfont,
  labelsep=period,justification=raggedright,singlelinecheck=true,skip=12pt}
\captionsetup[table]{name=Table,position=top}
\captionsetup[figure]{name=Figure,position=bottom}
\captionsetup[subfigure]{font={footnotesize,rm},labelfont=normalfont,labelformat=parens,
  labelsep=space,justification=centering,skip=12pt}
\captionsetup{subrefformat=parens}
\AtBeginEnvironment{table}{\footnotesize}
\AtBeginEnvironment{tabularx}{\footnotesize}
\setlength{\textfloatsep}{12pt}
\setlength{\intextsep}{12pt}
\setlength{\floatsep}{12pt}
% Avoid different equation gaps after short and full text lines.
\appto\normalsize{%
  \setlength{\abovedisplayskip}{12pt}%
  \setlength{\belowdisplayskip}{12pt}%
  \setlength{\abovedisplayshortskip}{12pt}%
  \setlength{\belowdisplayshortskip}{12pt}%
}
\setlength{\jot}{12pt}
\setlist{topsep=12pt,partopsep=0pt,itemsep=0pt,parsep=0pt}
\setlist[itemize,enumerate]{leftmargin=24pt}
\patchcmd{\thebibliography}{\sloppy}{\setlength{\itemsep}{12pt}\setlength{\parsep}{0pt}\sloppy}{}{\ClassError{rbe-report}{Could not configure bibliography spacing}{Check the base class version.}}
\raggedbottom
\newif\ifShowGuidance
\ShowGuidancetrue
\newcommand{\guidance}[1]{\ifShowGuidance{\par\addvspace{12pt}\begingroup\footnotesize\noindent\color{GuidanceGray}#1\par\endgroup\addvspace{12pt}}\fi}
\newcommand{\placeholder}[1]{\textcolor{GuidanceGray}{[#1]}}
\newcommand{\frontchapter}[1]{\chapter*{#1}\phantomsection\addcontentsline{toc}{chapter}{#1}}
\newcommand{\panel}[2]{\fbox{\parbox[c][#2][c]{0.90\linewidth}{\centering\footnotesize\placeholder{#1}}}}
\newcommand{\formatnote}[1]{\guidance{#1}}
\newcommand{\UnnumberedSection}[1]{\section*{#1}\phantomsection\addcontentsline{toc}{section}{#1}}
\newcommand{\ModuleLeader}{}
\newcommand{\Supervisor}{}
\newif\ifShowSupervisor
\ShowSupervisorfalse
\newcommand{\SchoolName}{}
\newcommand{\UniversityName}{}
\newcommand{\SchoolLogo}{}
\newcommand{\UniversityLogo}{}
% Running header on all pages after the independent title page.
\def\ps@plain{%
  \def\@oddhead{\normalfont\footnotesize\HeaderModuleCode\hfil\HeaderReportType}%
  \let\@evenhead\@oddhead
  \def\@oddfoot{\hfil\normalfont\footnotesize\thepage\hfil}%
  \let\@evenfoot\@oddfoot
}
\newcommand{\makereporttitle}{%
  \pagenumbering{roman}\thispagestyle{empty}
  \begingroup\setstretch{1.0}\setlength{\parindent}{0pt}
  \centering
  \begin{minipage}[c]{0.51\textwidth}
    \includegraphics[width=\linewidth]{\UniversityLogo}
  \end{minipage}\hfill
  \begin{minipage}[c]{0.43\textwidth}
    \includegraphics[width=\linewidth]{\SchoolLogo}
  \end{minipage}\par
  \vspace{36pt}
  {\fontsize{12}{14.5}\selectfont Academic year \AcademicYear\par}
  \vspace{12pt}
  {\fontsize{12}{14.5}\selectfont\textbf{\ModuleCode}\par\ModuleTitle\par}
  \vspace{72pt}
  {\bfseries\fontsize{12}{14.5}\selectfont\ReportType\par}
  \vspace{24pt}
  {\bfseries\fontsize{20}{24}\selectfont\ReportTitle\par}
  \vspace{36pt}
  {\fontsize{12}{14.5}\selectfont\AuthorName\par}
  \vspace{12pt}
  {\fontsize{12}{14.5}\selectfont Student ID: \StudentID\par}
  \vspace{72pt}
  {\fontsize{12}{14.5}\selectfont\SchoolName\par}
  {\fontsize{12}{14.5}\selectfont\UniversityName\par}
  \vspace{24pt}
  \ifShowSupervisor{\fontsize{12}{14.5}\selectfont Supervisor: \Supervisor\par}\fi
  \vspace{12pt}
  {\fontsize{12}{14.5}\selectfont Submission date: \SubmissionDate\par}
  \vspace{48pt}
  {\footnotesize\textcopyright\ \CopyrightName, \CopyrightYear\par}
  \endgroup
  \clearpage
}
\ifRBEThesis\else
\newcommand{\ModuleCode}{}
\newcommand{\ModuleTitle}{}
\newcommand{\AcademicYear}{}
\newcommand{\Semester}{}
\newcommand{\AssessmentName}{}
\newcommand{\ReportTitle}{}
\newcommand{\AuthorLine}{}
\newcommand{\AuthorMetadata}{}
\newcommand{\ReportDate}{}
\newcommand{\HeaderModuleCode}{\ModuleCode}
\newcommand{\HeaderReportType}{\AssessmentName}
\newif\ifFormatDemo\FormatDemotrue
\newif\ifShowContents\ShowContentstrue
\newcommand{\RBEFrontHeading}[1]{%
  \par\noindent{\normalfont\bfseries\fontsize{16}{20}\selectfont #1\par}\nobreak\vspace{24pt}}
\renewcommand{\tableofcontents}{\RBEFrontHeading{\contentsname}\@starttoc{toc}}
\patchcmd{\thebibliography}{\section*{\refname}}{\RBEFrontHeading{\refname}\phantomsection\addcontentsline{toc}{section}{\refname}}{}{\ClassError{rbe-report}{Could not configure bibliography heading}{Check the article class version.}}
\renewcommand*{\l@section}[2]{\addvspace{12pt}\@dottedtocline{1}{0pt}{24pt}{#1}{#2}}
\def\ps@rbefirst{\ps@plain\def\@oddhead{}\let\@evenhead\@oddhead}
\newcommand{\makereportfront}{%
  \thispagestyle{rbefirst}
  \begingroup\setlength{\parindent}{0pt}\centering
  \begin{minipage}[c]{0.51\textwidth}
    \includegraphics[width=\linewidth]{\UniversityLogo}
  \end{minipage}\hfill
  \begin{minipage}[c]{0.43\textwidth}
    \includegraphics[width=\linewidth]{\SchoolLogo}
  \end{minipage}\par
  \vspace{12pt}
  {\normalsize Academic year \AcademicYear\par}
  {\normalsize\textbf{\ModuleCode}\par\ModuleTitle\par}
  \vspace{12pt}
  {\normalsize\bfseries\AssessmentName\par}
  \vspace{12pt}
  {\bfseries\fontsize{20}{24}\selectfont\ReportTitle\par}
  \vspace{12pt}
  {\normalsize\AuthorLine\par}
  \vspace{12pt}
  {\normalsize\SchoolName, \UniversityName\par}
  {\normalsize Module Leader: \ModuleLeader\par}
  \ifShowSupervisor{\normalsize Supervisor: \Supervisor\par}\fi
  {\normalsize Submission date: \ReportDate\par}
  \endgroup
  \ifbool{ShowContents}{\vspace{24pt}\tableofcontents}{}
  \clearpage
}
\fi
\pagestyle{plain}
\endinput
