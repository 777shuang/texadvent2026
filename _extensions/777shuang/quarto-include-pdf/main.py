from panflute import *
from pathlib import Path
from to_img import pdf_to_img, tex_to_pdf

def action(elem, doc):
    if isinstance(elem, Image):
        path = Path(elem.url)
        if path.suffix == ".tex":
            path = tex_to_pdf(path, elem.attributes.get("engine", "latexmk -lualatex"))
        if path.suffix == ".pdf":
            img_path = pdf_to_img(
                path,
                page_num=elem.attributes.get("page", 1),
                dpi=elem.attributes.get("dpi", 300)
            )
            elem.url = str(img_path)

def main(doc=None):
    return run_filter(action, doc=doc)

if __name__ == '__main__':
    main()