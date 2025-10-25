import { getHealthData, requestHealthPermission } from '@/src/native/healthkit';
import { useState } from 'react';
import { Button, NativeModules, StyleSheet, Text, View } from 'react-native';

export default function HomeScreen() {
  const [data, setData] = useState<any>(null);
  console.log(NativeModules.HealthKitBridge);
  console.log(Object.keys(NativeModules));
  const handleFetch = async () => {
    await requestHealthPermission();
    const result = await getHealthData();
    console.log('result : ', result);
    setData(result);
  };
  return (
    <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
      <Button title="Get Health Data" onPress={handleFetch} />
      {data && (
        <View style={{ marginTop: 20 }}>
          <Text>Steps: {data.steps}</Text>
          <Text>Heart Rate: {data.heartRate}</Text>
        </View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  titleContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  stepContainer: {
    gap: 8,
    marginBottom: 8,
  },
  reactLogo: {
    height: 178,
    width: 290,
    bottom: 0,
    left: 0,
    position: 'absolute',
  },
});
