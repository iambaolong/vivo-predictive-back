# vivo 预测返回动画常开（KernelSU 模块）

> 让 OriginOS 的预测返回动画在关闭开发者选项后依然保持开启。
>
> Keep vivo's predictive back animation enabled without leaving Developer Options on.

## 背景

OriginOS 把「预测返回动画」放在 **设置 → 系统 → 开发者选项** 里。一旦关闭开发者选项，系统会把对应的设置项重置为 `0`，动画随之失效，只能重新打开开发者选项再手动开启。

实测这个开关就是一条 secure 设置：

```
Settings.Secure.predict_back_enable   (0/1)
```

## 原理

1. 开机（`sys.boot_completed`）后写一次 `settings put secure predict_back_enable 1`；
2. 用系统自带的 `inotifyd` 监听 `/data/system/users/0` 与 `/data/system/users/0/settings_secure.xml`；
3. vivo 重置该值时 `settings_secure.xml` 会被改写，脚本约 1 秒内把值补回 `1`，并二次确认防止被后续写入覆盖。

全程不 hook 任何进程，不依赖 vivo 内部类名，系统升级后只要键名不变就继续有效。

## 验证环境

| 项目 | 值 |
| --- | --- |
| 系统 | OriginOS 7（Android 17） |
| 机型 | vivo X200 Pro mini（V2419A / PD2419） |
| Root | KernelSU |

> Magisk / APatch 理论兼容（依赖 `/data/adb/service.d` 同级的模块机制与 `inotifyd`），未实测。

## 安装

1. 下载 [Releases](../../releases) 里的 `vivo_predictive_back_v1.zip`；
2. KernelSU 管理器 → 模块 → 从本地安装 → 选择 zip；
3. 重启。

## 验证

```sh
adb shell su -c 'cat /data/local/tmp/vivo_predictive_back.log'
adb shell settings get secure predict_back_enable
```

日志应包含 `inotifyd start`；开关一次开发者选项后应出现 `restored predict_back_enable -> 1`。

## 文件说明

| 文件 | 作用 |
| --- | --- |
| `module.prop` | 模块信息 |
| `service.sh` | 开机写值 + 启动 inotifyd 监听 |
| `watch.sh` | 被 inotifyd 调用，检测到值被清 0 后写回 |
| `build.sh` | 打包 release zip |

## 说明与限制

- 模块会**始终**把值保持为 `1`，手动关闭预测返回开关也会被改回，这是预期行为；
- 只监听主用户（user 0）；
- 日志写在 `/data/local/tmp/vivo_predictive_back.log`，重启后清空；
- 卸载模块并重启后恢复系统原行为；想彻底还原可手动执行：
  ```sh
  adb shell settings put secure predict_back_enable 0
  ```

## 免责声明

修改系统设置存在风险，请自行评估。本项目仅在你拥有 root 权限并明确了解行为的前提下使用。

## License

[MIT](LICENSE)
