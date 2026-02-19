import { requireNativeModule } from "expo";

import { ExpoIosMovToMp4PickerModule as ExpoIosMovToMp4PickerModuleType } from "./ExpoIosMovToMp4Picker.types";

// This call loads the native module object from the JSI.
export default requireNativeModule<ExpoIosMovToMp4PickerModuleType>(
  "ExpoIosMovToMp4Picker",
);
