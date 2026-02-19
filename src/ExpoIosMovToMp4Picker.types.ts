import type { StyleProp, ViewStyle } from "react-native";

export type OnLoadEventPayload = {
  url: string;
};

export type ExpoIosMovToMp4PickerModuleEvents = {
  onChange: (params: ChangeEventPayload) => void;
};

export type ChangeEventPayload = {
  value: string;
};

export type ExpoIosMovToMp4PickerViewProps = {
  url: string;
  onLoad: (event: { nativeEvent: OnLoadEventPayload }) => void;
  style?: StyleProp<ViewStyle>;
};

export interface VideoRes {
  duration: number; // 11.485;
  fileSize: number; // 27531364;
  height: number; // 2796;
  mimeType: number; // "video/mp4";
  uri: string; // "file:///Users/mohammadhossain/Library/Developer/CoreSimulator/Devices/8447B063-2510-4BBA-9F77-826A65254235/data/Containers/Data/Application/41EA32AF-CCB1-41F1-8E62-9353BCE6976A/tmp/C6BC653C-C01B-43E9-BC84-A88A4702C35D.mp4";
  width: number; // 1290;
}

export interface AudioVideoRes {
  audioFileSize: number; //361249,
  audioMimeType: string; //"audio/m4a",
  audioUri: string; //"file:///Users/mohammadhossain/Library/Developer/CoreSimulator/Devices/8447B063-2510-4BBA-9F77-826A65254235/data/Containers/Data/Application/F32BD3A4-E2BA-459B-A871-778D1943A4EB/tmp/FD30B830-DAA7-4D27-A6A2-8FFFB5C578F7.m4a",
  duration: number; //22.266666666666666,
  height: number; //1280,
  videoFileSize: number; //3194881,
  videoMimeType: string; //"video/mp4",
  videoUri: string; //"file:///Users/mohammadhossain/Library/Developer/CoreSimulator/Devices/8447B063-2510-4BBA-9F77-826A65254235/data/Containers/Data/Application/F32BD3A4-E2BA-459B-A871-778D1943A4EB/tmp/4FFF1116-9963-4A7C-B0E1-87D023A3D81C.mp4",
  width: number; //720
}
