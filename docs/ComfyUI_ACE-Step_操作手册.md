ComfyUI ACE-Step 1.5

# 音乐生成工作流操作手册

*覆盖 Quick、ProControls、Reference 三套工作流的日常操作与参数说明*

| 项目 | 内容 |
| --- | --- |
| 适用环境 | ComfyUI Desktop / 后端 127.0.0.1:8000 |
| 工作流文件 | ACE_FullSong_Quick.json、ACE_FullSong_ProControls.json、ACE_FullSong_Reference.json |
| 模型方案 | ACE-Step 1.5 2B Turbo + qwen_0.6b/qwen_1.7b 文本编码器 + ace_1.5_vae |
| 推荐硬件策略 | 8GB 显存设备：batch size 固定 1，先 60 秒测试，再跑 180-240 秒完整歌 |
| 输出格式 | FLAC 作为无损制作文件，MP3 320k 作为快速试听文件 |
| 更新时间 | 2026-05-17 |

| 一句话使用原则<br>先用 Quick 跑 60 秒确认风格，再用 ProControls 调 BPM、调式、歌词、采样和 EQ；需要借参考音色或旋律气质时再切 Reference。 |
| --- |

## 目录

- [1. 一页速览](#1.-一页速览)
  - [三张工作流怎么选](#三张工作流怎么选)
  - [日常最稳流程](#日常最稳流程)
- [2. 日常操作手册](#2.-日常操作手册)
  - [2.1 打开和加载工作流](#2.1-打开和加载工作流)
  - [2.2 用 Quick 快速试歌](#2.2-用-quick-快速试歌)
  - [2.3 用 ProControls 做正式版本](#2.3-用-procontrols-做正式版本)
  - [2.4 用 Reference 做参考音色/气质](#2.4-用-reference-做参考音色气质)
  - [2.5 保存副本和版本管理](#2.5-保存副本和版本管理)
  - [2.6 输出和 Cubase 后续](#2.6-输出和-cubase-后续)
- [3. 工作流结构](#3.-工作流结构)
- [4. 调参总原则](#4.-调参总原则)
  - [推荐范围](#推荐范围)
- [5. 每一个可调参数详解](#5.-每一个可调参数详解)
  - [5.1 ComfyUI 顶部和侧栏](#5.1-comfyui-顶部和侧栏)
  - [5.2 模型加载参数](#5.2-模型加载参数)
  - [5.3 歌曲主控参数](#5.3-歌曲主控参数)
  - [5.4 文本、歌词、音乐条件参数](#5.4-文本、歌词、音乐条件参数)
  - [5.5 文本采样高级参数](#5.5-文本采样高级参数)
  - [5.6 采样生成参数](#5.6-采样生成参数)
  - [5.7 EQ 和音量参数（ProControls / Reference）](#5.7-eq-和音量参数procontrols--reference)
  - [5.8 导出和预览参数](#5.8-导出和预览参数)
  - [5.9 Reference 专属参数和连接](#5.9-reference-专属参数和连接)
- [6. 常用起手预设](#6.-常用起手预设)
- [7. 常见问题排查](#7.-常见问题排查)
  - [模型和工作流文件位置](#模型和工作流文件位置)
- [8. 日常检查清单](#8.-日常检查清单)

## 1. 一页速览

### 三张工作流怎么选

| 工作流 | 适合场景 | 默认重点 | 日常建议 |
| --- | --- | --- | --- |
| Quick | 快速出 demo、确认大方向 | 210 秒、8 steps、BPM 92、E minor | 先把 Song Duration 改成 45-60 秒，听方向对不对。 |
| ProControls | 认真调歌、出可筛选版本 | 210 秒、10 steps、BPM 96、EQ/音量/导出全开 | 日常主力。改 tags、lyrics、BPM、keyscale、seed、EQ。 |
| Reference | 上传参考音频后做音色/气质参考 | 210 秒、8 steps、BPM 88、A minor，带可选参考分支 | 先跑纯文本路径；要用参考时再接 ReferenceTimbreAudio 输出。 |

### 日常最稳流程

- 打开 ComfyUI Desktop，进入 http://127.0.0.1:8000。

- 左侧点“工作流”，选择 ACE_FullSong_Quick 或 ACE_FullSong_ProControls。

- 把 Song Duration 改成 60，batch_size 保持 1。

- 改 tags 和 lyrics，确认 language=zh、BPM、keyscale。

- 点击右上角“运行”。生成后在 PreviewAudio 试听。

- 满意方向后再改成 180、210 或 240 秒跑完整歌。

- 到 ComfyUI 输出目录里拿 FLAC/MP3，FLAC 进 Cubase 继续制作。

| 8GB 显存稳跑建议<br>不要把 batch_size 加大。完整歌第一次建议 180 或 210 秒，steps 先维持 8-12。风格不对优先改 tags、lyrics、BPM、seed，不要先乱改模型加载参数。 |
| --- |

## 2. 日常操作手册

### 2.1 打开和加载工作流

- 启动 ComfyUI Desktop。如果浏览器没有自动打开，手动访问 http://127.0.0.1:8000。

- 左侧导航点“工作流（w）”。如果看不到三张 ACE 工作流，点“刷新”。

- 选择 Quick、ProControls 或 Reference。画布会显示从左到右的节点链路。

- 如果界面提示缺少模型，先确认模型文件在 ComfyUI 的 models 目录中；不要把 ACE GitHub 项目模型和 ComfyUI split 模型混放。

### 2.2 用 Quick 快速试歌

- 打开 ACE_FullSong_Quick。

- 把 Quick - Song Duration 改为 45 或 60。

- 在 Quick - Lyrics, Tags, BPM, Key 里改 tags、lyrics、bpm、keyscale。

- 保持 steps=8、sampler=euler、scheduler=simple、batch_size=1。

- 点击“运行”。输出会同时保存 quick_flac 和 quick_mp3。

### 2.3 用 ProControls 做正式版本

- 打开 ACE_FullSong_ProControls。

- 先按 60 秒测试；听清楚方向后再改成 180-240 秒。

- 调 tags 决定编曲和人声气质，调 lyrics 决定结构和歌词内容。

- 探索阶段让 Seed 保持 randomize；听到满意方向后，记录实际 seed，再切 fixed 做复现和微调。

- 生成后用 3-Band EQ 做轻微修正，再用 Output Gain 控制最终音量。

- 输出文件名前缀默认在 ace_step/fullsong/procontrols_flac 和 procontrols_mp3 下。

### 2.4 用 Reference 做参考音色/气质

- 打开 ACE_FullSong_Reference。

- 先按纯文本路径跑一版，确认没有参考音频时也能正常生成。

- 准备 10-30 秒参考音频，主体干净、音色明确；可用 LoadAudio 节点上传，或先放到 <ComfyUI>\input 后再选。

- 默认参考分支是准备好的但没有接入生成。要启用参考，先断开 TextEncodeAceStepAudio1.5 直接连到 KSampler positive 的线。

- 然后把 Optional - Apply Reference Timbre 的输出接到 KSampler positive。TextEncode 到 ReferenceTimbreAudio 的输入线、LoadAudio 到 VAEEncodeAudio 的线都保留。

- 如果显存紧张或结果不稳定，断开参考分支，回到纯文本路径。

| Reference 接线判断<br>纯文本模式：KSampler positive 来自 TextEncodeAceStepAudio1.5。参考模式：KSampler positive 来自 ReferenceTimbreAudio；ReferenceTimbreAudio 自己仍然吃 TextEncode 条件和参考音频 latent。 |
| --- |

| Reference 的边界<br>Reference 不是一键扒谱，也不是严格克隆。它更适合借“音色、发声方式、编曲气质、旋律走向的感觉”。要完全复刻某首歌不是这套工作流的目标。 |
| --- |

### 2.5 保存副本和版本管理

- 把 Quick、ProControls、Reference 当母版。正式做一首歌前，先用 ComfyUI 的 Save As / Export workflow 另存副本。

- 副本文件名建议带歌名或日期，例如 ACE_FullSong_ProControls_歌名_20260517.json。

- 输出前缀也同步改成项目名，例如 ace_step/fullsong/歌名_v01_flac 和 歌名_v01_mp3，方便在 output 里筛选。

- 想复现一版，至少记录 workflow 文件名、seed、duration、BPM、keyscale、tags、lyrics 和使用的模型名。

- 不要为了版本管理去改模型路径或节点类型；日常只改白色输入框、下拉项和保存前缀。

### 2.6 输出和 Cubase 后续

| 输出 | 路径/前缀 | 用途 |
| --- | --- | --- |
| FLAC | <ComfyUI>\output\ace_step\fullsong\*_flac_*.flac | 无损，优先导入 Cubase 做剪辑、混音、母带。 |
| MP3 | <ComfyUI>\output\ace_step\fullsong\*_mp3_*.mp3 | 快速试听、发给别人听、做初筛。 |
| PreviewAudio | ComfyUI 画布内预览 | 生成完先听大方向，满意再去输出目录拿文件。 |

说明：当前 ComfyUI 内置保存节点稳定支持 FLAC、MP3、Opus；这里用 FLAC 代替 WAV 作为无损制作格式。

## 3. 工作流结构

| 区域 | 节点 | 作用 | 日常是否常改 |
| --- | --- | --- | --- |
| Step 1 - Load Models | UNETLoader / DualCLIPLoader / VAELoader | 加载 ACE 主模型、两个文本编码器和音频 VAE。 | 基本不改。 |
| Step 2 - Song Main Controls | Seed / Song Duration / Duration-Batch | 统一控制时长、随机种子和 batch。 | 常改 Seed 和 Song Duration。 |
| Step 3 - Lyrics / Style / Language | TextEncodeAceStepAudio1.5 | 把 tags、歌词、BPM、语言、调式变成生成条件。 | 最常改。 |
| Step 4 - Sampling | AuraFlow Shift / KSampler | 根据条件生成音频 latent。 | 少量调 steps、seed。 |
| Step 5 - Decode / Post / Export | VAEDecodeAudio / EQ / Gain / Preview / Save | 解码成音频，做简单后期并保存。 | Pro/Reference 可调 EQ、音量和文件名。 |
| Optional Reference | LoadAudio / VAEEncodeAudio / ReferenceTimbreAudio | 把参考音频编码后作为音色/气质参考。 | 只有用 Reference 时动。 |

| 看节点线的方式<br>每条线代表数据从左流到右。模型、CLIP、VAE、条件、Latent、Audio 是不同类型的数据。日常只需要动白色输入框和下拉框，不需要重新布线，除非你正在启用 Reference 分支。 |
| --- |

## 4. 调参总原则

| 目标 | 优先改 | 少动或不动 | 理由 |
| --- | --- | --- | --- |
| 风格不对 | tags、lyrics、BPM、keyscale、seed | 模型加载参数 | 模型是地基，风格主要由文本条件和 seed 决定。 |
| 结构散 | lyrics 分段、duration、tags 里的 song structure | steps 拉很高 | 结构通常来自歌词段落和提示词，而不是采样步数。 |
| 人声不对 | tags 里的 vocal 描述、language、reference 音频 | VAE/CLIP | 人声气质主要在文本条件和参考音频里。 |
| 声音浑 | EQ：低频、中频、高频；Output Gain | 重新下载模型 | 轻微后期能解决很多听感问题。 |
| 生成太慢或爆显存 | duration 降到 45-60 测试，batch_size=1，steps=8 | batch_size 增大 | 8GB 显存最怕并行和超长音频。 |

### 推荐范围

- 快速测试：duration 45-60 秒，steps 8，batch_size 1。

- 完整歌：duration 180-240 秒，steps 8-12，batch_size 1。

- 慢歌：BPM 68-88；流行中速：BPM 88-108；舞曲/摇滚：BPM 110-140。

- EQ 先用小动作：每次 1-2 dB。生成音频后进 Cubase 再做精修。

## 5. 每一个可调参数详解

### 5.1 ComfyUI 顶部和侧栏

| 参数/按钮 | 默认/建议 | 作用 | 怎么用 |
| --- | --- | --- | --- |
| 批次数量 | 1 | 让同一个队列连续运行几次。 | 保持 1。想多出版本，优先改 seed 后手动跑几次。 |
| 运行 | 点击执行 | 把当前工作流加入队列并开始生成。 | 改完参数后点一次。生成期间不要频繁重复点击。 |
| 取消当前任务 | 需要时使用 | 停止正在生成的任务。 | 卡住或发现时长/BPM 写错时再用。 |
| 工作流侧栏 | Quick/Pro/Reference | 选择要加载的工作流。 | 日常主用 ProControls；快速试方向用 Quick。 |
| 保存/另存工作流 | Save / Save As | 把当前参数和布线保存为工作流文件。 | 正式项目先另存副本，别直接覆盖三张母版。 |

### 5.2 模型加载参数

| 参数 | 默认值 | 作用 | 建议 |
| --- | --- | --- | --- |
| unet_name | acestep_v1.5_turbo.safetensors | ACE-Step 主扩散模型，决定生成能力和速度。 | 保持不变。以后试 XL 才切 XL 模型。 |
| weight_dtype | default | 模型权重加载精度策略。 | 保持 default。显存调优时再测试 fp8/bf16 等选项。 |
| clip_name1 | qwen_0.6b_ace15.safetensors | 第一文本编码器，把提示词转成条件。 | 保持不变。 |
| clip_name2 | qwen_1.7b_ace15.safetensors | 第二文本编码器，增强文本理解。 | 保持不变。 |
| type | ace | 告诉 DualCLIPLoader 按 ACE 类型加载。 | 保持 ace。 |
| device | default | 文本编码器放置位置。 | 保持 default。除非排查显存。 |
| vae_name | ace_1.5_vae.safetensors | 音频 VAE，负责 latent 和真实音频之间转换。 | 保持不变。 |

### 5.3 歌曲主控参数

| 参数 | 默认值 | 作用 | 建议 |
| --- | --- | --- | --- |
| Song Duration / value | 210 | 总时长，单位秒，同时连接到 latent 长度和文本编码 duration。 | 测试 45-60；完整歌 180-240。改这里，不要改灰色 duration。 |
| seconds | 210（连线后灰色） | EmptyAceStep1.5LatentAudio 的音频 latent 长度。 | 由 Song Duration 控制，不直接改。 |
| duration | 210（连线后灰色） | TextEncode 里的目标时长条件。 | 由 Song Duration 控制，不直接改。 |
| batch_size | 1 | 一次生成几条音频。 | 8GB 显存设备 固定 1。 |
| Seed / value | 0 + randomize | 统一控制文本条件 seed 和 KSampler seed。 | 探索用 randomize；满意后记录实际 seed，把模式改 fixed 复现和微调。 |

### 5.4 文本、歌词、音乐条件参数

| 参数 | 默认值 | 作用 | 建议 |
| --- | --- | --- | --- |
| tags | Mandarin pop full song... | 风格提示词，决定曲风、人声、乐器、混音方向。 | 尽量用英文标签，写 genre、vocal、arrangement、mix、song structure。 |
| lyrics | 示例中文完整歌词 | 歌词和段落结构。 | 用 [verse]、[pre-chorus]、[chorus]、[bridge] 清楚分段。 |
| seed | 由 Seed 节点控制 | 文本编码阶段的随机性。 | 不单独改，让总控 Seed 统一管理。 |
| bpm | Quick 92 / Pro 96 / Reference 88 | 目标速度。 | 模型不一定百分百锁死，但会明显影响节奏感。 |
| timesignature | 4 | 拍号，通常对应 4/4。 | 流行歌保持 4；三拍子或华尔兹可测试 3。 |
| language | zh | 人声语言条件。 | 中文歌保持 zh；英文歌改 en；其他语言以下拉菜单为准。 |
| keyscale | Quick/Pro: E minor；Reference: A minor | 目标调式。 | 后续要进 Cubase 配工程调性时很有用。 |
| generate_audio_codes | true | 启用音频 code 生成。 | 保持 true。关掉通常不适合这套完整生成流程。 |

### 5.5 文本采样高级参数

| 参数 | 默认值 | 作用 | 建议 |
| --- | --- | --- | --- |
| cfg_scale | Quick 2.0 / Pro 2.2 / Reference 2.0 | 文本条件强度。越高越贴提示词，过高可能僵。 | 常用 1.8-2.5。风格跑偏可略升。 |
| temperature | Quick/Reference 0.85；Pro 0.82 | 随机性。越高越发散，越低越保守。 | 常用 0.75-0.95。想稳降一点，想新鲜升一点。 |
| top_p | Quick/Reference 0.90；Pro 0.92 | 核采样范围，控制候选概率累积。 | 常用 0.85-0.95。太低可能单调，太高可能散。 |
| top_k | 0 | 限制候选数量；0 通常表示不额外限制。 | 保持 0。需要更保守可试 20-80。 |
| min_p | 0 | 过滤太低概率候选；0 表示关闭。 | 保持 0。想收紧可试 0.02-0.08。 |

### 5.6 采样生成参数

| 参数 | 默认值 | 作用 | 建议 |
| --- | --- | --- | --- |
| steps | Quick/Reference 8；Pro 10 | 扩散采样步数。越高越慢，未必线性变好。 | 8-12 最实用。先别超过 16。 |
| cfg | 1.0 | KSampler 层面的 guidance。 | ACE 这套保持 1.0。主要调 TextEncode 的 cfg_scale。 |
| sampler_name | euler | 采样器算法。 | 保持 euler。想实验再切其他采样器做 A/B。 |
| scheduler | simple | 步数调度方式。 | 保持 simple。 |
| denoise | 1.00 | 去噪强度。1 表示完整生成。 | 完整从零生成保持 1。低值更像变体/重绘，不是日常主线。 |
| AuraFlow shift | 3 | AuraFlow 采样偏移，影响生成轨迹和结构稳定性。 | 不熟悉先保持 3；做 A/B 时只小幅改动，并记录 seed 和结果。 |

### 5.7 EQ 和音量参数（ProControls / Reference）

| 参数 | 默认值 | 作用 | 建议 |
| --- | --- | --- | --- |
| low_gain_dB | 0.0 | 低频增益。正值更厚，负值更干净。 | 每次 1-2 dB。轰就 -1/-2，薄就 +1/+2。 |
| low_freq | 100 | 低频分频点。 | 80-150 常用。人声流行可先 100。 |
| mid_gain_dB | 0.0 | 中频增益，影响人声存在感和鼻音。 | 人声闷可 +1，高鼻音/挤可 -1。 |
| mid_freq | 1000 | 中频中心频率。 | 700-2000 常用。 |
| mid_q | 0.707 | 中频 Q 值，越高越窄。 | 0.5-1.2 常用。先保持默认。 |
| high_gain_dB | 0.0 | 高频增益，影响空气感、齿音和亮度。 | 暗就 +1，刺就 -1/-2。 |
| high_freq | 5000 | 高频分频点。 | 4000-8000 常用。 |
| volume | 0 | 最终输出音量增益。 | 保持 0。太响削波就降 -1 到 -3。 |

### 5.8 导出和预览参数

| 节点/参数 | 默认值 | 作用 | 建议 |
| --- | --- | --- | --- |
| PreviewAudio | 无参数 | 在 ComfyUI 内试听生成结果。 | 先听 Preview，再去文件夹拿成品。 |
| Save FLAC / filename_prefix | ace_step/fullsong/*_flac | 保存无损 FLAC。 | 可改前缀做项目分类，例如 ace_step/demo/歌名_flac。 |
| Save MP3 / filename_prefix | ace_step/fullsong/*_mp3 | 保存 MP3。 | 可改前缀做版本管理。 |
| Save MP3 / quality | 320k | MP3 编码码率。 | 保持 320k。只做小文件预览时可降。 |

### 5.9 Reference 专属参数和连接

| 节点/参数 | 默认值 | 作用 | 建议 |
| --- | --- | --- | --- |
| LoadAudio / audio | 空 | 选择参考音频文件。 | 10-30 秒、主体干净；可上传或放到 ComfyUI\input 后选择。 |
| VAEEncodeAudio | 无可调参数 | 把参考音频编码为 latent。 | 不需要改。 |
| ReferenceTimbreAudio | 默认输出未接入 | 把参考 latent 注入条件。 | 要启用必须把它的输出接到 KSampler positive。 |
| KSampler positive 输入 | 默认接 TextEncode 输出 | 决定正面生成条件来源。 | 纯文本用默认线；参考模式断开默认线，改接 ReferenceTimbreAudio 输出。 |

## 6. 常用起手预设

| 目标 | tags 写法示例 | BPM/调式 | 备注 |
| --- | --- | --- | --- |
| 现代华语流行女声 | Mandarin pop, emotional female vocal, warm piano, soft guitar, tight pop drums, clean modern mix, verse pre-chorus chorus bridge | 88-100 / E minor 或 A minor | 最稳的完整歌起点。 |
| 抒情钢琴歌 | Mandarin piano ballad, intimate female vocal, sparse verse, emotional chorus, warm strings pad, radio ready vocal mix | 68-84 / A minor | 歌词段落要写清楚，避免编曲太满。 |
| 短视频副歌向 | Mandarin catchy pop, strong hook chorus, bright synth, punchy drums, memorable melody, clean vocal upfront | 96-120 / C major 或 E minor | 副歌歌词要短，重复点明确。 |
| 流行摇滚 | Mandarin pop rock, emotional vocal, electric guitar layers, driving drums, big chorus, polished rock mix | 100-132 / E minor | 高频和中频后期注意别刺。 |
| 电子舞曲 | Mandarin dance pop, energetic female vocal, sidechain synth bass, four on the floor drums, bright hook, club pop mix | 118-128 / A minor | 先 60 秒确认律动，完整歌再跑。 |

| 提示词写法<br>tags 不要只写一个曲风名。最好同时写：语言、人声、曲风、乐器、结构、混音目标。例如 “Mandarin pop, emotional female vocal, warm piano, tight pop drums, verse pre-chorus chorus, clear lead vocal”。 |
| --- |

## 7. 常见问题排查

| 现象 | 可能原因 | 处理方式 |
| --- | --- | --- |
| 工作流列表里看不到三张 ACE | 侧栏未刷新或目录没加载 | 点“工作流”侧栏的刷新；确认文件在 user/default/workflows。 |
| 提示缺少模型 | 模型文件不在 ComfyUI models 对应目录 | 确认 diffusion_models、text_encoders、vae 三类模型都存在。 |
| 生成很慢 | 完整歌时长长、steps 高、首次加载模型 | 先跑 60 秒；完整歌保持 steps 8-12；第一次加载会更慢。 |
| 显存不够或任务失败 | batch_size 太大、时长太长、参考分支增加压力 | batch_size=1；duration 降到 60 测试；Reference 先回纯文本。 |
| 结果和提示词差太多 | tags 太泛、歌词结构不清、seed 不合适 | 重写 tags，明确 vocal/arrangement/structure；换 seed。 |
| Reference 没效果 | 参考分支默认没有接到 KSampler positive | 断开 TextEncode 直连，把 ReferenceTimbreAudio 输出接到 KSampler positive。 |
| 找不到输出 | 前缀保存在 ace_step 子目录 | 看 <ComfyUI>\output\ace_step\fullsong。 |
| 想要 WAV | 当前工作流用内置 SaveAudio/SaveAudioMP3 | 用 FLAC 作为无损文件进 Cubase；需要 WAV 可在 Cubase 或 ffmpeg 转。 |

### 模型和工作流文件位置

| 类别 | 位置 |
| --- | --- |
| 工作流 | <ComfyUI>\user\default\workflows |
| 输出 | <ComfyUI>\output\ace_step |
| 主模型 | <ComfyUI>\models\diffusion_models\acestep_v1.5_turbo.safetensors |
| 文本编码器 | <ComfyUI>\models\text_encoders\qwen_0.6b_ace15.safetensors / qwen_1.7b_ace15.safetensors |
| VAE | <ComfyUI>\models\vae\ace_1.5_vae.safetensors |

## 8. 日常检查清单

| 阶段 | 检查项 |
| --- | --- |
| 生成前 | 选择正确工作流：Quick 试方向，ProControls 做正式，Reference 做参考。 |
| 生成前 | Song Duration 已设置：测试 45-60，完整 180-240。 |
| 生成前 | batch_size=1。 |
| 生成前 | tags 包含语言、人声、曲风、乐器、结构、混音目标。 |
| 生成前 | lyrics 有清楚段落标记。 |
| 生成前 | BPM、keyscale、language 正确。 |
| 生成后 | 先在 PreviewAudio 试听。 |
| 生成后 | 筛选 MP3，满意的 FLAC 导入 Cubase。 |
| 生成后 | 记录好 seed、BPM、keyscale 和 tags，方便复现。 |
| 生成后 | 正式项目另存 workflow 副本，并把输出前缀改成项目名或版本号。 |
| 生成后 | 如果方向不对，先改 tags/lyrics/seed，不急着动模型和采样器。 |
