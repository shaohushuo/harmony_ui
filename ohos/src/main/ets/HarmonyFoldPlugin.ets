import { display, window, uiMaterial } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import {
  AbilityAware, AbilityPluginBinding, FlutterPlugin, FlutterPluginBinding,
  MethodCall, MethodCallHandler, MethodChannel, MethodResult
} from '@ohos/flutter_ohos';

// Use the hosting ability's main window, never the global last-focused
// window. Flutter checks the physical view size before consuming the data.
export default class HarmonyFoldPlugin implements FlutterPlugin, AbilityAware, MethodCallHandler {
  private channel?: MethodChannel;
  private context?: common.UIAbilityContext;
  private host?: window.Window;
  private listening: boolean = false;
  private changed = (): void => {
    this.channel?.invokeMethod('changed', null);
  };

  getUniqueClassName(): string {
    return 'HarmonyFoldPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), 'harmony_ui/fold');
    this.channel.setMethodCallHandler(this);
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.context = binding.getAbility().context;
    this.changed();
  }

  private observe(host: window.Window): void {
    if (this.host === host) return;
    this.stop();
    this.host = host;
    this.listening = true;
    try { display.on('foldStatusChange', this.changed); } catch (_) {}
    try { display.on('foldDisplayModeChange', this.changed); } catch (_) {}
    try { host.on('windowRectChange', this.changed); } catch (_) {}
  }

  private stop(): void {
    if (!this.listening) return;
    this.listening = false;
    try { display.off('foldStatusChange', this.changed); } catch (_) {}
    try { display.off('foldDisplayModeChange', this.changed); } catch (_) {}
    try { this.host?.off('windowRectChange', this.changed); } catch (_) {}
    this.host = undefined;
  }

  onDetachedFromAbility(): void {
    this.stop();
    this.context = undefined;
    this.changed();
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.stop();
    this.channel?.setMethodCallHandler(null);
    this.channel = undefined;
  }

  private snapshot(): number[] {
    if (!this.context || !display.isFoldable()) return [];
    const host = this.context.windowStage.getMainWindowSync();
    this.observe(host);
    const props = host.getWindowProperties();
    const region = display.getCurrentFoldCreaseRegion();
    if (!region || region.displayId !== props.displayId) return [];
    const rect = props.windowRect;
    const values: number[] = [rect.width, rect.height, display.getFoldStatus()];
    region.creaseRects.forEach((crease: display.Rect) => {
      values.push(crease.left - rect.left, crease.top - rect.top, crease.width, crease.height);
    });
    return values;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    // API 26. Module enablement and device capability, not a user preference.
    if (call.method === 'materialCapabilities') {
      try {
        const supported = uiMaterial.isImmersiveMaterialSupported();
        const enabled = uiMaterial.getMaterialInfo().state !== uiMaterial.MaterialState.DISABLE;
        const low = supported && uiMaterial.getGlobalMaterialLevel() === uiMaterial.MaterialLevel.SMOOTH;
        result.success([supported, enabled, low]);
      } catch (_) {
        result.success(null);
      }
      return;
    }
    if (call.method !== 'snapshot') {
      result.notImplemented();
      return;
    }
    let values: number[] = [];
    try {
      values = this.snapshot();
    } catch (_) {
      // The window can disappear during a display switch.
    }
    result.success(values);
  }
}
