import { requireNativeView } from 'expo';
import * as React from 'react';

import { ExpoIosMovToMp4PickerViewProps } from './ExpoIosMovToMp4Picker.types';

const NativeView: React.ComponentType<ExpoIosMovToMp4PickerViewProps> =
  requireNativeView('ExpoIosMovToMp4Picker');

export default function ExpoIosMovToMp4PickerView(props: ExpoIosMovToMp4PickerViewProps) {
  return <NativeView {...props} />;
}
