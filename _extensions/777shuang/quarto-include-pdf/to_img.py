import pypdfium2
from pathlib import Path
from PIL import Image
from typing import cast
import subprocess
import os
from utils import fast_hash_str, check_file_update
import shutil

def pdf_to_img(input_path: Path, outdir: Path | None = None, page_num=1, dpi=300):
    if outdir is None:
        outdir = input_path.parent
    output_path = outdir / f"{input_path.stem}-{page_num}.png"

    if check_file_update(input_path, output_path):
        with Image.open(output_path) as img:
            if dpi == img.info.get("dpi"):
                # 画像がすでに生成されていたらスキップ
                return output_path

    page_num = int(page_num)
    dpi = int(dpi)
    with pypdfium2.PdfDocument(input_path) as pdf:
        page = pdf[page_num-1]
        bitmap = page.render(scale=dpi/72) #scale=1が72DPIに相当
        img = cast(Image.Image, bitmap.to_pil())
        img.save(output_path)
    return output_path

def tex_to_pdf(input_path: Path, engine: str|None = None):
    pdf_path = input_path.parent / f"{input_path.stem}.pdf"
    output_path = None
    if engine is None:
        output_path = pdf_path.parent / f"{pdf_path.stem}.pdf"
        engine = "latexmk -lualatex"
    else:
        output_path = pdf_path.parent / f"{pdf_path.stem}-{fast_hash_str(engine)}.pdf"

    if not check_file_update(input_path, output_path):
        subprocess.run(
            f'{engine} "{input_path.name}"',
            cwd=input_path.parent,
            check=True,
            capture_output=True,
            text=True,
            shell=True,
        )
        if pdf_path != output_path:
            shutil.copy2(pdf_path, output_path)

    return output_path