import { NativeModule, requireNativeModule } from "expo";

import { ExpoIosMovToMp4PickerModuleEvents } from "./ExpoIosMovToMp4Picker.types";

declare class ExpoIosMovToMp4PickerModule extends NativeModule<ExpoIosMovToMp4PickerModuleEvents> {
  PI: number;
  hello(): string;
  setValueAsync(value: string): Promise<void>;
}

// This call loads the native module object from the JSI.
export default requireNativeModule<ExpoIosMovToMp4PickerModule>(
  "ExpoIosMovToMp4Picker",
);
