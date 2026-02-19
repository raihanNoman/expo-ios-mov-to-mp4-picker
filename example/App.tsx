import ExpoIosMovToMp4Picker, {
  AudioVideoRes,
} from "expo-ios-mov-to-mp4-picker";
import { useState } from "react";
import { Button, StyleSheet, Text } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

export default function App() {
  const [loading, setLoading] = useState(false);
  const [res, setRes] = useState<Partial<AudioVideoRes>>();

  async function onPress() {
    if (loading) return;
    try {
      setLoading(true);
      console.log("launching...");
      const res = await ExpoIosMovToMp4Picker.pickVideoAsync();

      console.log("✅", res);

      setRes(res);
    } catch (e) {
      console.log("err picking", { res });
    } finally {
      setLoading(false);
    }
  }
  return (
    <SafeAreaView style={styles.root}>
      <Text>{res?.videoUri || res?.audioUri}</Text>

      <Button title="Launch Photos" onPress={onPress} />
    </SafeAreaView>
  );
}
const styles = StyleSheet.create({
  preview: {
    padding: 24,
    borderRadius: 18,
    height: 400,
    width: 300,
    backgroundColor: "#888",
    paddingBottom: 24,
  },
  root: { flex: 1, alignItems: "center", justifyContent: "center" },
});
