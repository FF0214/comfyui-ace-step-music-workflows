# ComfyUI ACE-Step Music Workflows

三套面向完整歌曲生成的 ComfyUI ACE-Step 1.5 工作流：快速 demo、精细调参、参考音色/气质。默认以 8GB 显存设备稳跑为优先，适合先 45-60 秒测试，再跑 180-240 秒完整歌。

## What Is Included

| 文件 | 用途 |
| --- | --- |
| `workflows/ACE_FullSong_Quick.json` | 快速出 demo，默认 210 秒、8 steps。 |
| `workflows/ACE_FullSong_ProControls.json` | 日常主力，暴露 BPM、调式、采样、EQ、音量和导出质量。 |
| `workflows/ACE_FullSong_Reference.json` | 带可选参考音频分支，用于参考音色、发声方式或编曲气质。 |
| `docs/ComfyUI_ACE-Step_操作手册.docx` | 可离线阅读和打印的操作手册。 |
| `docs/ComfyUI_ACE-Step_操作手册.md` | GitHub 在线阅读版。 |
| `scripts/download_models.ps1` | 下载 ComfyUI split 模型文件。 |

## Requirements

- ComfyUI Desktop 或可加载 ACE-Step 1.5 内置节点的 ComfyUI。
- Windows PowerShell，用于运行模型下载脚本。
- 推荐 8GB 以上显存；8GB 设备请保持 `batch_size=1`，先短时长测试。

## Install

1. 把 `workflows/*.json` 复制到：

   ```text
   <ComfyUI>/user/default/workflows
   ```

2. 下载模型。脚本会优先使用 `COMFYUI_ROOT`；未设置时会尝试在用户文档目录下寻找常见的 ComfyUI 目录。也可以显式指定：

   ```powershell
   $env:COMFYUI_ROOT = "D:\ComfyUI"
   .\scripts\download_models.ps1
   ```

3. 确认模型位于：

   ```text
   <ComfyUI>/models/diffusion_models/acestep_v1.5_turbo.safetensors
   <ComfyUI>/models/text_encoders/qwen_0.6b_ace15.safetensors
   <ComfyUI>/models/text_encoders/qwen_1.7b_ace15.safetensors
   <ComfyUI>/models/vae/ace_1.5_vae.safetensors
   ```

4. 启动或刷新 ComfyUI，在工作流列表中打开 `ACE_FullSong_Quick`、`ACE_FullSong_ProControls` 或 `ACE_FullSong_Reference`。

## Daily Use

- 先用 Quick：把 `Song Duration` 改成 45-60 秒，确认曲风、歌词结构、BPM 和调式。
- 正式版本用 ProControls：固定满意 seed 后，小幅调整 tags、lyrics、BPM、EQ 和保存前缀。
- 完整歌建议：`duration=180-240`、`steps=8-12`、`batch_size=1`。
- 输出默认保存为 FLAC 和 MP3。FLAC 适合进 DAW 继续剪辑、混音和母带。

## Reference Workflow

Reference 默认保留纯文本路径，参考分支准备好了但未接入生成。

启用参考音频时：

1. 准备 10-30 秒干净参考音频，主体明确。
2. 在 `LoadAudio` 中选择参考音频。
3. 断开 `TextEncodeAceStepAudio1.5 -> KSampler positive` 的默认线。
4. 连接 `ReferenceTimbreAudio -> KSampler positive`。

它更适合参考音色、发声方式、编曲气质和旋律走向感觉，不是严格扒谱或克隆。

## Model Files And License Notes

模型权重不随本仓库分发。下载脚本指向 Comfy-Org 的 Hugging Face 仓库：

- https://huggingface.co/Comfy-Org/ace_step_1.5_ComfyUI_files

ACE-Step 1.5 上游模型页：

- https://huggingface.co/ACE-Step/Ace-Step1.5

请按上游模型卡和许可证使用模型文件。本仓库中的脚本、工作流和文档默认使用 MIT License。
