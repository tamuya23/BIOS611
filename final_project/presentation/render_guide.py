#!/usr/bin/env python3
"""Render the bilingual rehearsal guide from its synchronized project sources.

Requirements: Python with WeasyPrint, Pandoc, and a Chinese-capable font such
as Noto Sans CJK SC. This optional presentation renderer does not change the
report analysis pipeline.
"""
from __future__ import annotations

import argparse
import base64
import hashlib
import html
import json
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def escape(value: object) -> str:
    return html.escape(str(value), quote=True)


def markdown_fragment(text: str, pandoc: str) -> str:
    return subprocess.run(
        [pandoc, '--from=gfm', '--to=html5'], input=text,
        text=True, capture_output=True, check=True
    ).stdout


def sources(refs: list[str]) -> str:
    parts = []
    for ref in refs:
        if ref.startswith('https://'):
            if 'kaggle.com' in ref:
                label = 'Kaggle MoA data'
            elif 'LISHarvard' in ref:
                label = 'Organizer feature mappings'
            else:
                label = ref
            parts.append(f'<a href="{escape(ref)}">{escape(label)}</a>')
        else:
            parts.append(escape(ref))
    return '<div class="source">Sources: ' + ' · '.join(parts) + '</div>'


def build_html(content: dict, md_text: str, css: str, pandoc: str) -> str:
    # The PDF reflows the same scripts and Q&A from the Markdown guide. Fail
    # rather than silently exporting an out-of-date mixture of source files.
    for slide in content['slides']:
        if slide['english_spoken_script'] not in md_text:
            raise ValueError(f"Guide Markdown is out of sync for slide {slide['number']}")
        if slide['section'] == 'main' and slide['short_spoken_script'] not in md_text:
            raise ValueError(f"Guide Markdown short script is out of sync for slide {slide['number']}")
    for question in content['questions_and_answers']:
        if question['english_answer'] not in md_text:
            raise ValueError(f"Guide Markdown is out of sync for question {question['number']}")

    slides = [s for s in content['slides'] if s['section'] == 'main']
    backup = [s for s in content['slides'] if s['section'] == 'backup']
    labels = ['研究问题和数据', '分数与重复测量', '分布与长尾', '同药物配对差异',
              '基因与细胞评分', '未见药物的预测', '结论与后续方向', '复现流程']
    rows = ''.join(
        '<tr>' + ''.join(f'<td>{escape(x)}</td>' for x in
                         (s['number'], labels[i], f"{s['estimated_seconds']} 秒", f"{s['short_seconds']} 秒")) + '</tr>'
        for i, s in enumerate(slides)
    )
    full = content['metadata']['estimated_main_seconds']
    short = content['metadata']['short_plan_seconds']
    overview = f'''
    <section class="page overview">
      <p class="kicker">BIOS 611 · Muyao Tang</p>
      <h1>展示讲稿与答辩准备</h1>
      <p class="subtitle">Dose, Duration, and Cellular Response</p>
      <div class="intro chinese">8 页主幻灯片 + 2 页备用页。课程材料尚未说明个人展示时长。
      本指南按约 6–8 分钟排练，并提供约 4–5 分钟的压缩讲法；这些是排练建议，不是课程规定。</div>
      <p class="section-label">排练路线</p>
      <table><thead><tr><th>页码</th><th>主要内容</th><th>完整稿</th><th>压缩稿</th></tr></thead><tbody>{rows}</tbody></table>
      <p class="small chinese">表定时合计：完整稿 {full//60} 分 {full%60:02d} 秒，压缩稿 {short//60} 分 {short%60:02d} 秒。
      备用页只在提问时使用。先讲坐标和统计单位，再说每张图的一个主要结果。</p>
      <p class="section-label">两个分数与统计单位</p>
      <table><thead><tr><th>分数</th><th>含义</th></tr></thead><tbody>
      <tr><td>Cell score</td><td>100 个标准化细胞特征的均值。0 对应对照平均值，不能换算成存活百分比。</td></tr>
      <tr><td>Gene score</td><td>772 个标准化基因特征的 RMS。越大表示整体偏离对照越多，对照噪声参考约为 1。</td></tr>
      </tbody></table>
      <p class="chinese">先按同时间、同剂量的 vehicle 对照标准化特征，再计算每条记录的分数，最后平均同药物、同条件的重复记录。
      图 1–3 使用 3,084 种完整药物；预测分析使用全部 3,288 种合格处理药物的已有条件。D1、D2 的实际浓度未知。</p>
      <p class="small chinese">PPT 使用可编辑图表：分布页使用箱线图，回归页使用置信区间边界线。
      报告额外叠加小提琴层或区间阴影，数据与区间相同。GitHub 最后处理，本指南没有假定仓库已上传。</p>
      <div class="source">Source guide: docs/presentation_guide_zh.md · Slide content: presentation/content.json</div>
    </section>'''
    sections = [overview]
    for slide in slides:
        bullet_html = ''.join(f'<li>{escape(b)}</li>' for b in slide['bullets'])
        orientation = '<ul class="key-points">' + bullet_html + '</ul>'
        preview = ROOT/'presentation/guide_figures'/f"slide-{slide['number']:02d}.png"
        if preview.is_file():
            image_data = base64.b64encode(preview.read_bytes()).decode()
            orientation = f'''<div class="orientation">
              <figure><img src="data:image/png;base64,{image_data}"
                alt="Actual presentation slide {slide['number']} thumbnail">
                <figcaption>实际幻灯片缩略图，帮助定位对应图表。</figcaption></figure>
              <ul class="key-points">{bullet_html}</ul></div>'''
        script_html = markdown_fragment(slide['english_spoken_script'], pandoc)
        cn_html = markdown_fragment(slide['chinese_explanation'], pandoc)
        short_html = markdown_fragment(slide['short_spoken_script'], pandoc)
        extra = ''
        if slide['number'] == 2:
            extra = '<p class="small chinese">记忆顺序：匹配对照标准化，逐记录算分数，同药同条件平均。Gene RMS 先计算，再平均。</p>'
        elif slide['number'] == 6:
            extra = '<p class="small chinese">指标别混淆：36.5% 是 RMSE 相对降低；69.3% 是单药平均绝对误差降低的测试药物比例。</p>'
        elif slide['number'] == 8:
            extra = '<pre><code>' + '\n'.join(escape(c) for c in slide.get('commands', [])) + '</code></pre>'
        sections.append(f'''
        <section class="page slide-page">
          <div class="page-header">
            <p class="kicker">MAIN SLIDE {slide['number']} / 8</p>
            <h2>{escape(slide['title'])}</h2>
            <p class="meta">完整讲法约 {slide['estimated_seconds']} 秒 · 压缩讲法约 {slide['short_seconds']} 秒</p>
          </div>
          {orientation}
          <p class="section-label">English script</p>
          <div class="english">{script_html}</div>
          <div class="box chinese"><h3>中文理解和讲解顺序</h3>{cn_html}</div>
          {extra}
          <p class="section-label">Short version</p>
          <div class="short">{short_html}</div>
          {sources(slide['source_refs'])}
        </section>''')
    # Four Q&A pages. A fixed count makes the rehearsal guide easy to browse
    # while allowing each answer to stay on one page with its Chinese note.
    questions = content['questions_and_answers']
    for start in (0, 4, 8, 12):
        subset = questions[start:start+4]
        blocks = []
        for q in subset:
            blocks.append(f'''
              <article class="qa">
                <h3>{q['number']}. {escape(q['english_question'])}</h3>
                <p class="answer">{escape(q['english_answer'])}</p>
                <p class="cn-note">{escape(q['chinese_note'])}</p>
                {sources(q['source_refs'])}
              </article>''')
        sections.append(f'''<section class="page qa-page">
        <div class="page-header"><p class="kicker">QUESTIONS AND ANSWERS</p>
        <h2>答辩准备 {start+1}–{start+len(subset)}</h2>
        <p class="meta">先说英文答案的主要意思，再按需要补充细节。</p></div>
        {''.join(blocks)}</section>''')
    bblocks = []
    for s in backup:
        bblocks.append(f'''<div class="box">
        <h3>Backup {s['number']}: {escape(s['title'])}</h3>
        <p class="english">{escape(s['english_spoken_script'])}</p>
        <p class="chinese">{escape(s['chinese_explanation'])}</p>
        </div>''')
    pdf_target = 'report.pdf' if 'make report.pdf' in slides[-1].get('commands', []) else 'report.html'
    sections.append(f'''<section class="page backup">
      <div class="page-header"><p class="kicker">BACKUP SLIDES AND OPTIONAL DEMO</p>
      <h2>备用页与项目演示</h2></div>
      {''.join(bblocks)}
      <p class="section-label">可选的 30–45 秒演示</p>
      <ol class="chinese">
        <li>提前打开报告、Makefile 和终端。课程材料尚未明确要求现场运行代码。</li>
        <li>展示数据下载、准备、模型、统计汇总、作图和报告的独立目标。</li>
        <li>在项目根目录运行 <code>make {pdf_target}</code>。若显示 up to date，说明 Make 正在复用已有结果。</li>
        <li>用下方 dry run 展示完整重建的命令。它不执行分析，不能当作重建验证。</li>
      </ol>
      <pre><code>make -n -B {pdf_target}</code></pre>
      <p class="chinese">完整重建应在展示前完成。实际验证范围见 <code>docs/validation.md</code>。
      当前已验证本地 R 重建，Docker 容器实测仍待完成。GitHub 按计划最后处理。</p>
      <div class="source">Sources: README.md · Makefile · docs/validation.md · scripts/04_regression.R · scripts/06_statistical_summaries.R</div>
    </section>''')
    digest = hashlib.sha256(md_text.encode()).hexdigest()
    return f'''<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">
    <title>MoA Presentation Guide</title><meta name="author" content="Muyao Tang">
    <meta name="source-md-sha256" content="{digest}"><style>{css}</style></head><body>
    {''.join(sections)}</body></html>'''


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--html-output', type=Path, default=ROOT/'presentation/guide.html')
    ap.add_argument('--pdf-output', type=Path, default=ROOT/'presentation/guide.pdf')
    ap.add_argument('--pandoc', default=shutil.which('pandoc'))
    args = ap.parse_args()
    if not args.pandoc:
        raise SystemExit('Pandoc is required. Run in the project environment or pass --pandoc PATH.')
    content = json.loads((ROOT/'presentation/content.json').read_text())
    md_text = (ROOT/'docs/presentation_guide_zh.md').read_text()
    css = (ROOT/'presentation/guide.css').read_text()
    page = build_html(content, md_text, css, args.pandoc)
    args.html_output.parent.mkdir(parents=True, exist_ok=True)
    args.pdf_output.parent.mkdir(parents=True, exist_ok=True)
    args.html_output.write_text(page)
    from weasyprint import HTML
    HTML(string=page, base_url=str(ROOT/'presentation')).write_pdf(args.pdf_output)
    print(json.dumps({'html':str(args.html_output), 'pdf':str(args.pdf_output),
                      'main_slides':8, 'questions':len(content['questions_and_answers']),
                      'expected_pages':14}))


if __name__ == '__main__':
    main()
