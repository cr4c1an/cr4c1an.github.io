# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal website for **杨淏翔 (YANG Haoxiang)** deployed to `https://cr4c1an.github.io`. Built with **Hugo** + **Toha theme**, supporting Chinese/English bilingual.

- **Framework:** Hugo (static site generator)
- **Theme:** [hugo-toha/toha](https://github.com/hugo-toha/toha) (portfolio theme with 26+ language i18n)
- **Deployment:** GitHub Pages via GitHub Actions
- **URL:** `https://cr4c1an.github.io`

## Quick start — use `./manage.sh`

```bash
./manage.sh serve        # 本地预览 → http://localhost:1313
./manage.sh build        # 生产构建
./manage.sh deploy       # 构建并推送到 GitHub（自动触发部署）
./manage.sh post "标题"  # 一键创建中英双语博客文章
./manage.sh resume       # 交互式编辑简历数据
./manage.sh              # 显示帮助
```

The script auto-sets PATH for Go, Hugo, and Node.js. It also auto-installs npm deps if needed.

## Architecture

```
.
├── hugo.yaml              # Main config: bilingual, theme, features
├── data/
│   ├── en/                # English data files
│   │   ├── author.yaml    #   Name, contacts, summary
│   │   ├── site.yaml      #   Copyright, site meta
│   │   └── sections/      #   about, skills, experiences, education, projects
│   └── zh-cn/             # Chinese data files (mirrors en/ structure)
├── content/
│   └── posts/             # Blog posts (per-language: *.en.md, *.zh-cn.md)
├── assets/images/         # Images processed by Hugo (author avatar, etc.)
├── static/                # Static files served as-is (PDFs, favicon, etc.)
├── themes/toha/           # Toha theme (git submodule)
└── .github/workflows/deploy.yml  # GitHub Actions deployment
```

### Key design decisions

- **Hugo Modules with local replace:** The project uses Hugo Modules (`go.mod` + `module.imports` in `hugo.yaml`). The theme is a git submodule at `themes/toha/`, and `go.mod` uses a `replace` directive to map `github.com/hugo-toha/toha/v4 => ./themes/toha`. This means the theme is version-controlled via git submodule but integrated via the standard Hugo module system.
- **Bilingual via Hugo i18n:** Two languages (`zh-cn` default, `en` secondary). Content files use `*.zh-cn.md` / `*.en.md` suffixes. Data files are duplicated in `data/zh-cn/` and `data/en/`. The theme's `zh-cn.toml` i18n file provides UI translations.
- **Section data in YAML:** Each homepage section (About, Skills, Experiences, Education, Projects) is configured via YAML files in `data/<lang>/sections/`. Enable/disable sections with `enable: true/false`.

## Content structure

| Content | Location | Notes |
|---|---|---|
| Homepage sections | `data/<lang>/sections/*.yaml` | About, skills, experiences, education, projects |
| Author info | `data/<lang>/author.yaml` | Name, avatar, contacts, tagline |
| Blog posts | `content/posts/` | File naming: `slug.en.md`, `slug.zh-cn.md` |
| Static files | `static/` | PDFs, favicon, etc. |

## Configuration

All site settings in `hugo.yaml`:

- **baseURL:** `https://cr4c1an.github.io`
- **Languages:** `zh-cn` (default, weight 1) and `en` (weight 2)
- **Features:** Toggle in `params.features` — blog, portfolio, comments, analytics, dark mode, math, etc.

## Adding content

```bash
# Add a blog post (create both language versions)
hugo new content posts/my-post.zh-cn.md
hugo new content posts/my-post.en.md

# Add experience (edit data files)
vim data/zh-cn/sections/experiences.yaml
vim data/en/sections/experiences.yaml
```

## Deployment

Push to `main` → GitHub Actions builds and deploys to `gh-pages` branch → served at `cr4c1an.github.io`.

**Required repo settings:**
- Settings → Actions → General → Workflow permissions: Read and write
- Settings → Pages → Source: GitHub Actions

## Theme notes

- **Do NOT edit** files inside `themes/toha/` — it's a git submodule. Changes would be lost on update.
- To customize, override theme templates by placing modified copies in the project's `layouts/` directory.
- The `i18n/` directory in the project root can override theme translations — copy from `themes/toha/i18n/` and modify.
- Toha version is pinned via git submodule commit. To upgrade: `git submodule update --remote themes/toha`.
