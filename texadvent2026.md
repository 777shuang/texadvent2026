---
title: LuaLaTeXの上位互換？〜rust製LuaLaTeX「retex」を試す〜
tags:
  - LaTeX
  - LuaLaTeX
  - Rust
  - texadvent2026
---


:::note info

[TeX ＆ LaTeX Advent Calendar 2026](https://adventar.org/calendars/13419)の17日目の記事です。 16日目は清水 団さんの[Rust製TeX「texres」v0.7.10でLuaTeX-jaが使えるようになった：日本語の文書をもう一度確かめる](https://zenn.dev/dannchu/articles/texres-v0710-luatexja)でした。 18日目はrice8yさんの[MusiXPSにおけるスラーの自動調整の仕組み](https://qiita.com/rice8y/items/f3f8e56b4f8e410d95b2)です。

なお，本稿は全て人の手で書きました。

:::

# はじめに

皆さんご存じの通り，TeXは極めて「歴史の長い」ソフトウェアです。 現代でもマトモな日本語組版を行おうとすると，品質や保守性を重視するならばLuaLaTeXが第一候補になる[^1]でしょう。

しかしながら欠点もあります。LaTeX，とりわけLuaLaTeXは**コンパイルが遅い😵‍💫**のです[^2]。

そこで本稿では，LuaLaTeXをRustで再実装し，高速化を行うプロジェクト[**retex**](https://gitlab.com/severin-lemaignan/retex)について，どれくらい実用的なのかざっくり検証することにします。

# retexの基本情報を整理

retexは**LLMによって**Rustで書き直されたエンジンです。 LuaLaTeXとの互換性を謳っています。

## 名称

ReTeXではありません。retex(**全て小文字**)です⚠️

ChatGPTは平気でReTeXと書いてきます。

## ベンチマーク

公式のREADMEによると，

- arXivにある論文やCTANのパッケージ文書647件のうち，640件でコンパイル結果が一致
- LuaLaTeXに比べおよそ2倍の高速化

だそうです。

もちろん作成者側が行ったベンチマークなので，恣意的に選んだサンプルの可能性もあります。けれども筆者が実際に触ってみた感覚では，2倍程度の高速化は伊達じゃなさそうです。

## パッケージはどう扱うの

- TeX Liveがインストールされている場合

-\>それを使う

- パッケージが不足している場合
- TeX Liveがインストールされていない場合

-\> **自動でダウンロード**

Tectonicのようですね☺️

# 本題: 実用性はどうなの

:::note warn

本稿では**retex 2.10.10**を使って検証しています。

最新版では異なる可能性があります。

:::

:::note info

以下では，LuaLaTeXとretexの組版の結果を比較するにあたり，紙面左上に使用したエンジンを表示します。

- ![LuaLaTeX](https://raw.githubusercontent.com/777shuang/texadvent2026/fe901908421c6d70cd4e63746732bb1dc8781280/tex/showengine-fbfa898f-1.png)

- ![retex](https://raw.githubusercontent.com/777shuang/texadvent2026/fe901908421c6d70cd4e63746732bb1dc8781280/tex/showengine-97ae0d7d-1.png)

これを実現するために以下のスタイルファイルを作成しています。 LaTeXのソースコード一式は[777shuang/texadvent2026](https://github.com/777shuang/texadvent2026/tree/main/tex)に置いてあります。

``` latex
\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{showengine}

\usepackage[absolute,overlay]{textpos}
\usepackage{xcolor}

\newif\ifretex
\directlua{
    if status.retex_shell_in_process ~= nil then
        tex.sprint(string.char(92) .. "retextrue")
    else
        tex.sprint(string.char(92) .. "retexfalse")
    end
}

\setlength{\TPHorizModule}{1mm}
\setlength{\TPVertModule}{1mm}
\textblockorigin{0mm}{0mm}


\NewDocumentCommand{\showengine}{s}{
    \IfBooleanTF{#1}
    {
        \begin{textblock}{50}(5,5)
            \showengine
        \end{textblock}
    }
    {
        \ifretex
            \fcolorbox{orange}{orange!10}{
                \textbf{retexで実行しています}
            }
        \else
            \fcolorbox{blue}{blue!10}{
                \textbf{Lua\LaTeX で実行しています}
            }
        \fi
    }
}
```

:::

## 日本語組版

できます。

公式のREADMEにも`luatexja`への対応が明記されています。

### 縦書きはできるの

:::note info

<details open>

<summary>ソースコード</summary>
&#10;

``` latex
\documentclass[tate]{jlreq}

\usepackage{bxjalipsum}

\usepackage{showengine}

\title{縦書きのテスト}

\begin{document}
	
	\maketitle
	
	\showengine
	
	\jalipsum[1-3]{wagahai}
\end{document}
```

</details>

:::

| LuaLaTeX | retex |
|----|----|
| ![LuaLaTeX](https://raw.githubusercontent.com/777shuang/texadvent2026/216d67927ebd344a3102d392602b9bd4d448eab5/tex/tate-fbfa898f-1.png) | コンパイルできなかった😢[^3] |

アレレ??

ちなみに，ltjtbookを使っても同様に無理でした。

## ゆきだるま⛄️

皆さんご存じの通り、技術文書作成においてキホン的な要素といえばゆきだるま⛄️です[^4]。

もしretexが雪だるまを出力できなければ，非本質ということになりますが…

:::note info

<details>

<summary>ソースコード</summary>
&#10;

**scsnowmanパッケージのマニュアルに付随するサンプルを改変しました**

``` latex
\documentclass[twocolumn]{ltjsarticle}
\usepackage{showengine}

\usepackage{lltjext}
\usepackage[margin=21truemm]{geometry}
\usepackage[svgnames]{xcolor}
\usepackage{scsnowman}
\title{\textsf{scsnowman}パッケージの実用例}
\author{Hironobu Yamashita}
\begin{document}
\showengine* % 使っているエンジンを左上に表示

\maketitle

% ふつうのゆきだるま
これはゆきだるま\scsnowman です。

% 雪ありゆきだるま
今日の天気は\scsnowman[snow]です。

% 帽子をかぶったゆきだるま
ゆきだるま\scsnowman[hat]が帽子をかぶりました。

% 帽子をかぶったゆきだるま（帽子の色は青）
私は青い帽子をかぶった\scsnowman[hat=blue]が大好きです。

% 帽子とマフラー付（マフラーの色は赤）
マフラー\scsnowman[hat=true,muffler=red]を付けてあげましょう。

% 腕あり
腕も作って\scsnowman[hat=true,muffler=red,arms=true]あげましょう。

% サイズ変更
小\scsnowman、
中\scsnowman[scale=3]、
大\scsnowman[scale=5]。

% ゆきだるま三兄弟
\begin{table}[htb]
  \begin{tabular}{ccc}
    \texttt{U+2603} & \texttt{U+26C4} & \texttt{U+26C7} \\
    \texttt{\small SNOWMAN} & \texttt{\small SNOWMAN WITHOUT SNOW} & \texttt{\small BLACK SNOWMAN} \\
    \scsnowman[scale=5,body=false,snow=true] & \scsnowman[scale=5,body=false,snow=false] & \scsnowman[scale=5,body=true,snow=true]
  \end{tabular}
\end{table}

\begin{table}[htb]
  \begin{tabular}{ccc}
    \texttt{U+2603} & \texttt{U+26C4} & \texttt{U+26C7} \\
    \texttt{\small SNOWMAN} & \texttt{\small SNOWMAN WITHOUT SNOW} & \texttt{\small BLACK SNOWMAN} \\
    \scsnowman[scale=5,body=false,snow=true,muffler=true] & \scsnowman[scale=5,body=false,snow=false,muffler=true] & \scsnowman[scale=5,body=true,snow=true,muffler=true]
  \end{tabular}
\end{table}

\begin{table}[htb]
  \begin{tabular}{ccc}
    \texttt{U+2603} & \texttt{U+26C4} & \texttt{U+26C7} \\
    \texttt{\small SNOWMAN} & \texttt{\small SNOWMAN WITHOUT SNOW} & \texttt{\small BLACK SNOWMAN} \\
    \scsnowman[scale=5,body=false,snow=true,hat=true,arms=true] & \scsnowman[scale=5,body=false,snow=false,hat=true,arms=true] & \scsnowman[scale=5,body=true,snow=true,hat=true,arms=true]
  \end{tabular}
\end{table}

\begin{table}[htb]
  \begin{tabular}{ccc}
    \texttt{U+????} & \texttt{U+????} & \texttt{U+????} \\
    \texttt{\small RED SNOWMAN} & \texttt{\small BLUE SNOWMAN} & \texttt{\small GREEN SNOWMAN} \\
    \scsnowman[scale=5,body=red,snow=red,hat=red] & \scsnowman[scale=5,body=blue,hat=blue,arms=blue,muffler=blue] & \scsnowman[scale=5,body=green,snow=green,arms=green]
  \end{tabular}
\end{table}

% 周囲の色に追随
テキストが黒色の場合\scsnowman[hat,muffler=red]、
{\color{blue}テキストが青色の場合\scsnowman[hat,muffler=red]、
{\color{green}テキストが緑色の場合\scsnowman[hat,muffler=red]}}、
元通り\scsnowman[hat,muffler=red]。

\newpage

\scsnowmandefault{body,hat,snow,muffler}%
私、黒\scsnowman 大輔は、1950年に黒\scsnowman 太郎の長男として
誕生しました。その後、黒\scsnowman 家には…

\scsnowmandefault{hat,snow,arms}%
お隣には白\scsnowman さんが住んでいました。白\scsnowman さんは、
宛名の文字を「\scsnowman」でなく「\scsnowman[arms=false,muffler]」
と書いてしまうとお手紙を読まずに食べてしまうような変わった方でした。
ただし、\scsnowman[hat=red]のように帽子に色が付いた宛名を見ると、
白\scsnowman さんは喜んでいました。

\medskip
% buttons で「ボタン」（マフラーの有無で微妙に位置が変わる）
\scsnowmandefault{scale=4,hat=Green,arms=Brown,snow=SkyBlue}%
\scsnowman[buttons=RoyalBlue,muffler=Red]%
\scsnowman[buttons=RoyalBlue]%
% mouthshape で「口の形」
\scsnowmandefault{scale=4,hat,muffler=Red}%
\scsnowman[mouthshape=smile]% にっこり
\scsnowman[mouthshape=frown]% しかめっ面
\scsnowman[mouthshape=tight]% 真一文字
% sweat で「汗」
\scsnowmandefault{scale=4,hat}%
\scsnowman[mouthshape=tight,arms,buttons,sweat]

ゆきだるまで箇条書き：
\makeitemsnowman
\begin{itemize}
  \item 動物
  \begin{itemize}
    \item 哺乳類
    \item 鳥類
    \item …
  \end{itemize}
  \item 植物
  \begin{itemize}
    \item 裸子植物
    \item 被子植物
    \begin{itemize}
      \item 単子葉類
      \item 双子葉類
      \begin{itemize}
        \item 合弁花類
        \item 離弁花類
      \end{itemize}
    \end{itemize}
  \end{itemize}
\end{itemize}
\makeitemother

\medskip
\begin{minipage}{16\zw}
ベースラインの調節なし：\par
Text,
\scsnowman[scale=1]%
\scsnowman[scale=4]%
\scsnowman[scale=7],
T.\par
ベースラインの調節あり：\par
Text,
\scsnowman[adjustbaseline,scale=1]%
\scsnowman[adjustbaseline,scale=4]%
\scsnowman[adjustbaseline,scale=7],
T.
\end{minipage}\quad
\begin{minipage}<t>{12\zw}
\scsnowmandefault{}
縦書ーきで\scsnowman[hat,muffler=red]のテスト。
私の大好きな\scsnowman[scale=2,muffler]\scsnowman[scale=2,hat]がたくさん。
{\color{red}色が\scsnowman[body]ついても、勿論大丈夫。}
\end{minipage}

\scsnowmandefault{adjustbaseline,scale=5.5}%
お正月：\scsnowman[eyes=false,mouth=false,mikan]%
\scsnowman[eyes=false,mouth=false,mikan=DarkOrange,leaf=DarkOliveGreen]

The World Day of Snowman:
\scsnowman[muffler=Red,arms=Brown,buttons=Green,broom=DarkGoldenrod]
\scsnowman[body,muffler=Red,arms=Brown,nose=Orange]

\end{document}
```

</details>

:::

| LuaLaTeX | retex |
|----|----|
| ![雪だるま(LuaLaTeX)](https://raw.githubusercontent.com/777shuang/texadvent2026/28d249554c700ae3b8ebf5b200bcf453472e52f0/tex/scsnowman-sample-fbfa898f-1.png) | ![雪だるま(retex)](https://raw.githubusercontent.com/777shuang/texadvent2026/28d249554c700ae3b8ebf5b200bcf453472e52f0/tex/scsnowman-sample-97ae0d7d-1.png) |

合格だ…

## フォント

フォントも難なく読み込めます。

:::note info

<details>

<summary>ソースコード</summary>
&#10;

``` latex
\documentclass{jlreq}

\usepackage[ipa]{luatexja-preset}
\usepackage{luatexja-fontspec}
\usepackage{scsnowman}
\usepackage{tabularray}
\usepackage[active,tightpage]{preview}

\usepackage{showengine}

\NewDocumentCommand{\fonttest}{m O{#1}}{{\jfontspec{#1}\fontspec{#2}ABCあいう漢字⛄️}}

\begin{document}
\begin{preview}
	\hbox{\showengine}
	\begin{tblr}{
			colspec={l c},
			hlines,
			row{1}  = {font=\bfseries, bg=gray!15},
		}
		フォント名 & ABCあいう漢字\scsnowman[hat,muffler,snow] \\
		JFドット東雲明朝 & \fonttest{JF-Dot-ShinonomeMin16.ttf} \\
		源暎ちくご明朝v3 & \fonttest{GenEiChikugoMin3-R.ttf} \\
		Cica & \fonttest{Cica}
	\end{tblr}
\end{preview}
\end{document}
```

</details>

:::

| LuaLaTeX | retex |
|----|----|
| ![LuaLaTeX](https://raw.githubusercontent.com/777shuang/texadvent2026/28d249554c700ae3b8ebf5b200bcf453472e52f0/tex/font-fbfa898f-1.png) | ![retex](https://raw.githubusercontent.com/777shuang/texadvent2026/28d249554c700ae3b8ebf5b200bcf453472e52f0/tex/font-97ae0d7d-1.png) |

### 仲間がいる゙よ‼‼

[9日目の記事](https://qiita.com/Yarakashi_Kikohshi/items/8b24f312c209b04ad633) でテーマになった「仲間がいる゙よ‼‼」もちゃんと表示できます。

:::note info

<details>

<summary>ソースコード</summary>
&#10;

[Typstであらゆる仮名に濁点を与えたい](https://qiita.com/zr_tex8r/items/1f8fc69ccab0150c061e#%E3%81%82%E3%81%A3%E3%81%A1%E3%81%AB%E3%82%82%E4%BB%B2%E9%96%93%E3%81%8C%E3%81%84%E3%82%8B%E3%82%99%E3%82%88%E3%81%AA%E8%A9%B1) から拝借しました。

``` latex
\documentclass{ltjsarticle}
\usepackage{showengine}
\usepackage[active,tightpage]{preview}
\usepackage{luatexja-fontspec}
% LuaTeX=jaの既定和文フォントは"原ノ味"
% \jChikugo で"源暎ちくご明朝v3"に切替
\newjfontfamily\jChikugo{GenEiChikugoMin3-R.ttf}
% \jHengana で"Noto Serif Hentaigana"に切替
\newjfontfamily\jHengana{NotoSerifHentaigana-VariableFont_wght.ttf}

\begin{document}
\begin{preview}
    \showengine

    \jChikugo
    仲間がいる゙よ‼‼

    \mcfamily % 原ノ味明朝
    オーカ゚ラス

    ネㇷ゚クス Lua{\LaTeX} エエイワンケ ソモ キ ヤ？

    生{\jHengana 𛁛𛂦゙}% 変体仮名の部分だけフォントを変える
\end{preview}
\end{document}
```

</details>

:::

| LuaLaTeX | retex |
|----|----|
| ![LuaLaTeX](https://raw.githubusercontent.com/777shuang/texadvent2026/3b5b04d4fcf607655a47d14f51cc1d419ec80a71/tex/nakama-fbfa898f-1.png) | ![retex](https://raw.githubusercontent.com/777shuang/texadvent2026/3b5b04d4fcf607655a47d14f51cc1d419ec80a71/tex/nakama-97ae0d7d-1.png) |

## 索引

索引を扱うのはやや面倒です。

retexが内蔵しているのは`makeindex`であり，`upmendex`ではありません。

`upmendex`を使うには，カレントディレクトリに`.latexmkrc`を作成し，次のように記述します。 ※TeX Liveのインストールが必要です

``` perl
$makeindex = 'upmendex %O -o %D %S';
```

:::note info

retexは`.latexmkrc`の読み込むことができ，

- `$makeindex`
- `$bibtex`
- `$biber`

に対応しています。

:::

では検証してみます。

``` latex

\documentclass[b5paper,25pt]{ltjsarticle}

\usepackage{makeidx}
\makeindex

\usepackage{showengine}
\usepackage{multicol}
\AddToHook{env/multicols/begin}{\showengine*}

\begin{document}

索引のテスト

あき\index{あき}

\newpage

アカ\index{アカ}

\printindex

\end{document}
```

実際に`upmendex`の有無で結果が変わります。

| `.latexmkrc`なし(retex内蔵の`makeindex`使用) | `.latexmkrc`あり(`upmendex`使用) |
|----|----|
| ![`.latexmkrc`なし](https://raw.githubusercontent.com/777shuang/texadvent2026/d3041881a9b987cda9f87f9bb93c4be4c884bea2/tex/index-76d96ec6-3.png) | ![`.latexmkrc`なし](https://raw.githubusercontent.com/777shuang/texadvent2026/d3041881a9b987cda9f87f9bb93c4be4c884bea2/tex/index-97ae0d7d-3.png) |

# 終わりに

retexは高速かつ，クオリティも本家LuaLaTeXに近く，(縦書きはコケたけど)かなり実用的な段階にあるということがわかりました。

似たコンセプトのtexresと比較しても対応できる文書の数は多いのではないでしょうか。

このように全部の文書をコンパイルできるわけではなさそうなので，普段LaTeXで文書を作成する際はプレビューにはretexを使い，最終的にPDFを書き出すときだけLuaLaTeXを使う，といった運用が良さそうです。 特に体感の動作速度はかなり良かったので。

## 余談

本稿は実験的に全てQuartoで書いてみました。 ソースコード一式は[777shuang/texadvent2026](https://github.com/777shuang/texadvent2026)に置いてあります。

[^1]: [pLaTeXが本格的にやばいかもという話](https://acetaminophen.hatenablog.com/entry/2021/06/18/022108)を参照

[^2]: LaTeXが書きにくいという指摘はナシですよ。Quartoを使えばLaTeXのめんどい部分から目を背けられますから。

[^3]: どうやら`\onecolumn`がコケているようです。`error (Package luatexja): Incompatible direction list can't be unboxed`と出ます。

[^4]: [8日目の記事](https://qiita.com/zr_tex8r/items/b0e9bdf9881093a74f7d)を参照
