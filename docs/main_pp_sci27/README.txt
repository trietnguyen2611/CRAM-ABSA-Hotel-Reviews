================================================================================
SCI-2027 Camera-Ready Copy (CRC) LaTeX Source Package
================================================================================
Paper ID   : 48
Title      : CRAM-ABSA: Multi-Task Rationale Alignment for Aspect-Based Hotel
             Review Assessment
Series     : Springer Lecture Notes in Networks and Systems (LNNS)
Conference : 9th International Conference on Smart Computing and Informatics
             (SCI-2027), Hanoi, Vietnam, 26-27 April 2027

Authors & Affiliations
----------------------
1. Triet Minh Pham Nguyen* (FPT University, Ho Chi Minh City, Vietnam)
   Email: nguyenphamminhtriet2611@gmail.com
2. Tien Hoang Duy Nguyen (FPT University, Ho Chi Minh City, Vietnam)
   Email: duytien2kar6@gmail.com
3. Duy Bui Anh Nguyen (FPT University, Ho Chi Minh City, Vietnam)
   Email: duybui0652@gmail.com
4. Thu Le* (FPT University, Ho Chi Minh City, Vietnam)
   Email: thulvm@fpt.edu.vn
5. Huong Bui* (HUTECH University, Ho Chi Minh City, Vietnam)
   Email: bd.huong@hutech.edu.vn
6. Hanh Thi My Le* (HUTECH University, Ho Chi Minh City, Vietnam)
   Email: ltm.hanh80@hutech.edu.vn
(* indicates corresponding authors)

Package Contents
----------------
- sn-article.tex          Main LaTeX manuscript (Springer llncs format)
- sn-bibliography.bib     BibTeX database (30 verified references)
- llncs.cls               Springer LNCS/LNNS document class (v2.26)
- splncs04.bst            Springer LNCS/LNNS bibliography style
- README.txt              This documentation file
- chart_img/              800-DPI PNG figures referenced in sn-article.tex:
    * 411_research_pipeline.png
    * 412_model_architecture.png
    * 43_aspect_frequency_distribution.png
    * 44_aspect_sentiment_breakdown.png
    * 49_cross_aspect_span_overlap.png
    * 45_rationale_length_by_aspect.png
    * 413_benchmark_comparison.png

Compilation Instructions (pdfLaTeX + BibTeX)
--------------------------------------------
Run the following four-step sequence from the directory containing sn-article.tex:

    pdflatex -interaction=nonstopmode sn-article.tex
    bibtex sn-article
    pdflatex -interaction=nonstopmode sn-article.tex
    pdflatex -interaction=nonstopmode sn-article.tex

Required TeX Packages
---------------------
Standard TeX Live / MiKTeX packages: fontenc, graphicx, multirow, amsmath,
amssymb, amsfonts, xcolor, textcomp, booktabs, enumitem, microtype, url,
hyperref.
================================================================================
