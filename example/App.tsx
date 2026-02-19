import ExpoIosMovToMp4Picker from "expo-ios-mov-to-mp4-picker";
import { useState } from "react";
import { Button, StyleSheet, View } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

export default function App() {
  const [loading, setLoading] = useState(false);

  async function onPress() {
    if (loading) return;
    try {
      setLoading(true);
    } catch (e) {
      const res = await ExpoIosMovToMp4Picker.pickVideoAsync();
      console.log("err picking", { res });
    } finally {
      setLoading(false);
    }
  }
  return (
    <SafeAreaView style={styles.root}>
      <View style={styles.preview} />
      <Button title="Launch Picker" onPress={onPress} />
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
