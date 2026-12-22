{ pkgs }:
pkgs.python313.withPackages (
  ps: with ps; [
    pynvim
    cairosvg
    pnglatex
    matplotlib
    seaborn
    keras
    tensorflow
    # scrapy
    scikit-learn
    sqlalchemy
    plotly
    pyperclip
    ipython
    ipykernel
    jupytext
    numpy
    # tqdm
    pandas
    pandas-stubs
    scipy
    jupyter-cache
    # jupyter
    jupyterlab-vim   # vim keybindings, prebuilt for JupyterLab 4
    jupyterlab
    notebook
  ]
)
