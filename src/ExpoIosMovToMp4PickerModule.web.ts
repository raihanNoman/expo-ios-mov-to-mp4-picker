import { registerWebModule, NativeModule } from "expo";

import {
  AudioVideoRes,
  ExpoIosMovToMp4PickerModule,
} from "./ExpoIosMovToMp4Picker.types";

class ExpoIosMovToMp4PickerWeb
  extends NativeModule<Record<never, never>>
  implements ExpoIosMovToMp4PickerModule
{
  async pickVideoAsync(): Promise<AudioVideoRes> {
    throw new Error("Expo ios mov to mp4 picker is not supported on web.");
  }
}

export default registerWebModule(
  ExpoIosMovToMp4PickerWeb,
  "ExpoIosMovToMp4PickerModule",
);
