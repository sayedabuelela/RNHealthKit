import { NativeModules } from 'react-native';
const { HealthKitBridge } = NativeModules;

export const requestHealthPermission = async () => {
    return await HealthKitBridge.requestAuthorization();
};


export const getHealthData = async () => {
    try {
        const result = await HealthKitBridge.getDailySummary();
        return result;
    } catch (e) {
        console.error(e);
    }
}
