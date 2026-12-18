\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{rbe-zh}[Chinese cover labels for the RBE group report]
\LoadClassWithOptions{rbe-report}
\patchcmd{\makereportfront}{Academic year \AcademicYear}{\AcademicYear 学年}{}{}
\patchcmd{\makereportfront}{Module Leader:}{课程负责人}{}{}
\patchcmd{\makereportfront}{Submission date:}{报告日期}{}{}
