/**
 * Node 单元测试使用的平台模型入口：把 `@deepseek-ai/dsh-client-ui-primitives` 指向
 * `form-model.ts` 源码，避开已发布 lib 内联的未声明依赖与 CSS Module。
 */

export type {
  SettingsFieldSpec,
  SettingsFieldState,
  SettingsFieldWrite,
  SettingsFormActions,
  SettingsFormPathOp,
  SettingsFormScope,
  SettingsFormScopeSnapshot,
  SettingsFormShell,
  SettingsSecretSpec,
} from '@deepseek-ai/dsh-client-ui-primitives/src/settings-form/form-model.ts';
export {
  SettingsFormModel,
  settingsNumberField,
  settingsTextField,
} from '@deepseek-ai/dsh-client-ui-primitives/src/settings-form/form-model.ts';
