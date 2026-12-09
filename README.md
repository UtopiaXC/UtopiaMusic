# Utopia Music

> Another Unofficial Cross-Platform Bilibili Music Client

这是一个以纯粹音乐播放为理念核心的B站第三方客户端，仅支持音频，你可以拿来听歌，听书，抑或是睡前听点长视频助眠。  
<br>
**界面设计效果见底部[UI/UX Demo](#uiux-demo)**  
<br>
本项目适用平台：iOS，Android，macOS，Windows，Linux。

## 下载

请在下载后的24小时内删除  
[最新正式版](https://github.com/UtopiaXC/UtopiaMusic/releases)

## 参考与感谢

API参考（已被DMCA）：[SocialSisterYi/bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)  
理念参考：[wood3n/biu](https://github.com/wood3n/biu)  
理念参考：[bbplayer-app/BBPlayer](https://github.com/bbplayer-app/BBPlayer)  
功能实现参考：[guozhigq/pilipala](https://github.com/guozhigq/pilipala)  
功能实现参考：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)  
视频内广告跳过功能提供（已被DMCA）：[hanydd/BilibiliSponsorBlock](https://github.com/hanydd/BilibiliSponsorBlock)  
视频内广告跳过功能提供（接手项目）：[BilibiliSponsorBlock/plugin](https://github.com/BilibiliSponsorBlock/plugin)

## 项目推荐

推荐一些我常用的一些关于B站的开源项目，纯推荐，不含推广。

- [Bilibili 线程撕裂者](https://github.com/MrTangLuyao/Bilibili-thread-ripper)
  ：由于本人居住在海外，因此访问B站经常由于路由到不合适的CDN或种种原因导致视频加载速度奇慢，有时1080P视频都无法观看。如果有类似困扰的朋友，可以试试这个BTR，可以多线程从CDN拉取视频源，在日本使用Docomo回线我个人体感是从看1080P都卡的程度加速到可以流畅看4K/8K的程度，对应Piliplus端也有，推荐去看一下README。
- [Bilibili Evolved](https://github.com/the1812/Bilibili-Evolved)：一个我一直用的Web端美化油猴脚本，可以做很多事情，推荐常用Web端的朋友尝试一下。

## 社区协作

本项目欢迎贡献代码。  
欢迎AI代码。但是提交AI代码前请务必人工审阅。  
请遵守社区规则提交issue与PR。

## 捐助

请不要在任何渠道以任何方式为本项目付出金钱。  
如果您想捐助本项目，您可以向慈善组织或开放源代码促进会（开源组织，OSI）捐款，我们会感激不尽。

## 用户协议与免责声明 / EULA

[EULA](assets/documentations/EULA.md)

## UI/UX Demo

当前Demo为v1.0.2版本。

移动端。以iOS为例，Android端有部分细节设置有所不同，但UI设计与操作逻辑一致。

| 播放器                                   | 发现                                         | 曲库                                       | 设置                                         |
|------------------------------------------|----------------------------------------------|--------------------------------------------|----------------------------------------------|
| ![player](assets/images/demo/player.png) | ![discover](assets/images/demo/discover.png) | ![library](assets/images/demo/library.png) | ![settings](assets/images/demo/settings.png) |

| AI/字幕                                        | 弹幕                                       | 多语言支持                                     | 系统播放控件                                                   |
|------------------------------------------------|--------------------------------------------|------------------------------------------------|----------------------------------------------------------------|
| ![subtitles](assets/images/demo/subtitles.png) | ![danmuku](assets/images/demo/danmuku.png) | ![languages](assets/images/demo/languages.png) | ![system_controller](assets/images/demo/system_controller.png) |

| 视频详情/相关推荐                                    | 所属合集/分P                                                   | 下载                                           | 实验性液态玻璃效果                             |
|------------------------------------------------------|----------------------------------------------------------------|------------------------------------------------|------------------------------------------------|
| ![video_detail](assets/images/demo/video_detail.png) | ![collection_belong](assets/images/demo/collection_belong.png) | ![downloads](assets/images/demo/downloads.png) | ![exp_glass](assets/images/demo/exp_glass.png) |

桌面端。以Windows为例，macOS与Linux下部分功能实现上方法不同，可能导致不同的效果。

- 发现![pc_discover](assets/images/demo/pc_discover.png)
- 播放器![pc_player](assets/images/demo/pc_player.png)
- 设置![pc_settings](assets/images/demo/pc_settings.png)
- 推荐视频与退出设置![pc_recommend_exit](assets/images/demo/pc_recommend_exit.png)