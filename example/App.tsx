import { useEvent } from "expo";
import ExpoIosMovToMp4Picker, {
  ExpoIosMovToMp4PickerView,
} from "expo-ios-mov-to-mp4-picker";
import { Button, ScrollView, Text, View } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

export default function App() {
  const onChangePayload = useEvent(ExpoIosMovToMp4Picker, "onChange");

  return (
    <SafeAreaView style={styles.container}>
      <Button title="Launch Picker" />
    </SafeAreaView>
  );
}

const styles = {
  header: {
    fontSize: 30,
    margin: 20,
  },
  groupHeader: {
    fontSize: 20,
    marginBottom: 20,
  },
  group: {
    margin: 20,
    backgroundColor: "#fff",
    borderRadius: 10,
    padding: 20,
  },
  container: {
    flex: 1,
    backgroundColor: "#eee",
  },
  view: {
    flex: 1,
    height: 200,
  },
};
