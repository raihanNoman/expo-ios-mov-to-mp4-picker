import { registerWebModule, NativeModule } from 'expo';

import { ExpoIosMovToMp4PickerModuleEvents } from './ExpoIosMovToMp4Picker.types';

class ExpoIosMovToMp4PickerModule extends NativeModule<ExpoIosMovToMp4PickerModuleEvents> {
  PI = Math.PI;
  async setValueAsync(value: string): Promise<void> {
    this.emit('onChange', { value });
  }
  hello() {
    return 'Hello world! 👋';
  }
}

export default registerWebModule(ExpoIosMovToMp4PickerModule, 'ExpoIosMovToMp4PickerModule');
