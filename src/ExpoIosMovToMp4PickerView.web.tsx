import * as React from 'react';

import { ExpoIosMovToMp4PickerViewProps } from './ExpoIosMovToMp4Picker.types';

export default function ExpoIosMovToMp4PickerView(props: ExpoIosMovToMp4PickerViewProps) {
  return (
    <div>
      <iframe
        style={{ flex: 1 }}
        src={props.url}
        onLoad={() => props.onLoad({ nativeEvent: { url: props.url } })}
      />
    </div>
  );
}
