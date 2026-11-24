//
//  MKSMTabBarController.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKSMTabBarController.h"

#import "MKMacroDefines.h"
#import "MKBaseNavigationController.h"

#import "MKAlertView.h"
#import "MKHudManager.h"

#import "MKSMInterface+MKSMConfig.h"

#import "MKLoRaController.h"
#import "MKSMLoRaPageModel.h"
#import "MKSMParkSettingsController.h"
#import "MKSMGeneralController.h"
#import "MKSMDeviceSettingController.h"

#import "MKSMCentralManager.h"

@interface MKSMTabBarController ()

/// 当触发
/// 01:表示连接成功后，1分钟内没有通过密码验证（未输入密码，或者连续输入密码错误）认为超时，返回结果， 然后断开连接
/// 02:修改密码成功后，返回结果，断开连接
/// 03:连续三分钟设备没有数据通信断开，返回结果，断开连接
/// 04:重启设备，就不需要显示断开连接的弹窗了，只需要显示对应的弹窗
/// 05:设备恢复出厂设置
@property (nonatomic, assign)BOOL disconnectType;

@property (nonatomic, assign)BOOL slaveOta;

/// 产品要求，进入debugger模式之后，设备断开连接也要停留在当前页面，只有退出debugger模式才进行正常模式通信
@property (nonatomic, assign)BOOL isDebugger;

@end

@implementation MKSMTabBarController

- (void)dealloc {
    NSLog(@"MKSMTabBarController销毁");
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    if (![[self.navigationController viewControllers] containsObject:self]){
        [[MKSMCentralManager shared] disconnect];
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadSubPages];
    [self addNotifications];
}

- (void)addNotifications {
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(gotoScanPage)
                                                 name:@"mk_sm_popToRootViewControllerNotification"
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(dfuUpdateComplete)
                                                 name:@"mk_sm_centralDeallocNotification"
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(centralManagerStateChanged)
                                                 name:mk_sm_centralManagerStateChangedNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(disconnectTypeNotification:)
                                                 name:mk_sm_deviceDisconnectTypeNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(deviceConnectStateChanged)
                                                 name:mk_sm_peripheralConnectStateChangedNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(deviceEnterDebuggerMode)
                                                 name:@"mk_sm_startDebuggerMode"
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(deviceStopDebuggerMode)
                                                 name:@"mk_sm_stopDebuggerMode"
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(receiveNoParkingCalibration:)
                                                 name:mk_sm_receiveNoParkingCalibrationResultNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(receiveSlaveUpdateResult:)
                                                 name:mk_sm_receiveSlaveUpdateResultNotification
                                               object:nil];
}

#pragma mark - notes
- (void)gotoScanPage {
    @weakify(self);
    [self dismissViewControllerAnimated:YES completion:^{
        @strongify(self);
        if ([self.delegate respondsToSelector:@selector(mk_sm_needResetScanDelegate:)]) {
            [(id<MKSMTabBarControllerDelegate>)self.delegate mk_sm_needResetScanDelegate:NO];
        }
    }];
}

- (void)dfuUpdateComplete {
    @weakify(self);
    [self dismissViewControllerAnimated:YES completion:^{
        @strongify(self);
        if ([self.delegate respondsToSelector:@selector(mk_sm_needResetScanDelegate:)]) {
            [(id<MKSMTabBarControllerDelegate>)self.delegate mk_sm_needResetScanDelegate:YES];
        }
    }];
}

- (void)disconnectTypeNotification:(NSNotification *)note {
    if (self.slaveOta) {
        return;
    }
    NSString *type = note.userInfo[@"type"];
    /// 02:连续三分钟设备没有数据通信断开，返回结果，断开连接
    /// 03:修改密码成功后，返回结果，断开连接
    /// 04:重启设备，就不需要显示断开连接的弹窗了，只需要显示对应的弹窗
    /// 05:设备恢复出厂设置
    self.disconnectType = YES;
    if ([type isEqualToString:@"02"]) {
        [self showAlertWithMsg:@"Password changed successfully! Please reconnect the device." title:@"Change Password"];
        return;
    }
    if ([type isEqualToString:@"03"]) {
        [self showAlertWithMsg:@"No data communication for 3 minutes, the device is disconnected." title:@""];
        return;
    }
    if ([type isEqualToString:@"04"]) {
        [self showAlertWithMsg:@"Reboot successfully!Please reconnect the device." title:@"Dismiss"];
        return;
    }
    if ([type isEqualToString:@"05"]) {
        [self showAlertWithMsg:@"Factory reset successfully!Please reconnect the device." title:@"Factory Reset"];
        return;
    }
    //异常断开
    NSString *msg = [NSString stringWithFormat:@"Device disconnected for unknown reason.(%@)",type];
    [self showAlertWithMsg:msg title:@"Dismiss"];
}

- (void)centralManagerStateChanged{
    if (self.disconnectType || self.slaveOta) {
        return;
    }
    if ([MKSMCentralManager shared].centralStatus != mk_sm_centralManagerStatusEnable) {
        [self showAlertWithMsg:@"The current system of bluetooth is not available!" title:@"Dismiss"];
    }
}

- (void)deviceConnectStateChanged {
     if (self.disconnectType || self.slaveOta) {
        return;
    }
    [self showAlertWithMsg:@"The device is disconnected." title:@"Dismiss"];
    return;
}

- (void)deviceEnterDebuggerMode {
    self.isDebugger = YES;
}

- (void)deviceStopDebuggerMode {
    self.isDebugger = NO;
}

- (void)receiveNoParkingCalibration:(NSNotification *)note {
    NSString *result = note.userInfo[@"result"];
    if (!ValidStr(result)) {
        return;
    }
    if ([result integerValue] == 1) {
        //无车校准结果为成功
        [self showCalibrationSuccessful];
        return;
    }
    //无车校准结果为失败
    [self showCalibrationFailed];
}

- (void)receiveSlaveUpdateResult:(NSNotification *)note {
    NSString *result = note.userInfo[@"result"];
    if (!ValidStr(result)) {
        return;
    }
    self.slaveOta = YES;
    NSString *message = @"Opps!Slave DFU Failed. Please try again!";
    if ([result integerValue] == 1) {
        //升级成功
        message = @"Slave DFU successfully.";
    }
    [self showAlertWithMsg:message title:@"Dismiss"];
}

#pragma mark - private method
- (void)showAlertWithMsg:(NSString *)msg title:(NSString *)title {
    //让setting页面推出的alert消失
    [[NSNotificationCenter defaultCenter] postNotificationName:@"mk_sm_needDismissAlert" object:nil];
    //让所有MKPickView消失
    [[NSNotificationCenter defaultCenter] postNotificationName:@"mk_customUIModule_dismissPickView" object:nil];
    
    @weakify(self);
    MKAlertViewAction *confirmAction = [[MKAlertViewAction alloc] initWithTitle:@"OK" handler:^{
        @strongify(self);
        if (!self.isDebugger) {
            [self gotoScanPage];
        }
    }];
    MKAlertView *alertView = [[MKAlertView alloc] init];
    [alertView addAction:confirmAction];
    [alertView showAlertWithTitle:title message:msg notificationName:@"mk_sm_needDismissAlert"];
}

- (void)showCalibrationSuccessful {
    @weakify(self);
    MKAlertViewAction *confirmAction = [[MKAlertViewAction alloc] initWithTitle:@"OK" handler:^{
        @strongify(self);
    }];
    MKAlertView *alertView = [[MKAlertView alloc] init];
    [alertView addAction:confirmAction];
    [alertView showAlertWithTitle:@"" message:@"Calibration successful!" notificationName:@"mk_sm_needDismissAlert"];
}

- (void)showCalibrationFailed {
    @weakify(self);
    MKAlertViewAction *tryAction = [[MKAlertViewAction alloc] initWithTitle:@"Try again" handler:^{
        @strongify(self);
        [self sendNoParkingCalibration];
    }];
    MKAlertViewAction *confirmAction = [[MKAlertViewAction alloc] initWithTitle:@"OK" handler:^{
        @strongify(self);
    }];
    MKAlertView *alertView = [[MKAlertView alloc] init];
    [alertView addAction:tryAction];
    [alertView addAction:confirmAction];
    [alertView showAlertWithTitle:@"" message:@"Calibration failed!" notificationName:@"mk_sm_needDismissAlert"];
}

- (void)sendNoParkingCalibration {
    [[MKHudManager share] showHUDWithTitle:@"Config..." inView:self.view isPenetration:NO];
    [MKSMInterface sm_noParkingCalibrationWithSucBlock:^{
        [[MKHudManager share] hide];
//        [self.view showCentralToast:@"Success"];
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        //AA06无返回结果，所以此处强制性抛出通知
        [[NSNotificationCenter defaultCenter] postNotificationName:@"mk_sm_receiveNoParkingCalibrationResultNotification"
                                                            object:nil
                                                          userInfo:@{@"result":@"0"}];
//        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)loadSubPages {
    MKLoRaController *loraPage = [[MKLoRaController alloc] init];
    loraPage.protocol = (id<MKLoRaPageProtocol>)[[MKSMLoRaPageModel alloc] init];
    loraPage.tabBarItem.title = @"LORA";
    loraPage.tabBarItem.image = LOADICON(@"MKLoRaWAN-SM", @"MKSMTabBarController", @"sm_lora_tabBarUnselected.png");
    loraPage.tabBarItem.selectedImage = LOADICON(@"MKLoRaWAN-SM", @"MKSMTabBarController", @"sm_lora_tabBarSelected.png");
    MKBaseNavigationController *advNav = [[MKBaseNavigationController alloc] initWithRootViewController:loraPage];

    MKSMParkSettingsController *ParkSettingsPage = [[MKSMParkSettingsController alloc] init];
    ParkSettingsPage.tabBarItem.title = @"PARKING";
    ParkSettingsPage.tabBarItem.image = LOADICON(@"MKLoRaWAN-SM", @"MKSMTabBarController", @"sm_position_tabBarUnselected.png");
    ParkSettingsPage.tabBarItem.selectedImage = LOADICON(@"MKLoRaWAN-SM", @"MKSMTabBarController", @"sm_position_tabBarSelected.png");
    MKBaseNavigationController *positionNav = [[MKBaseNavigationController alloc] initWithRootViewController:ParkSettingsPage];

    MKSMGeneralController *settingPage = [[MKSMGeneralController alloc] init];
    settingPage.tabBarItem.title = @"GENERAL";
    settingPage.tabBarItem.image = LOADICON(@"MKLoRaWAN-SM", @"MKSMTabBarController", @"sm_setting_tabBarUnselected.png");
    settingPage.tabBarItem.selectedImage = LOADICON(@"MKLoRaWAN-SM", @"MKSMTabBarController", @"sm_setting_tabBarSelected.png");
    MKBaseNavigationController *settingNav = [[MKBaseNavigationController alloc] initWithRootViewController:settingPage];
    
    MKSMDeviceSettingController *deviceInfo = [[MKSMDeviceSettingController alloc] init];
    deviceInfo.tabBarItem.title = @"DEVICE";
    deviceInfo.tabBarItem.image = LOADICON(@"MKLoRaWAN-SM", @"MKSMTabBarController", @"sm_device_tabBarUnselected.png");
    deviceInfo.tabBarItem.selectedImage = LOADICON(@"MKLoRaWAN-SM", @"MKSMTabBarController", @"sm_device_tabBarSelected.png");
    MKBaseNavigationController *deviceInfoPage = [[MKBaseNavigationController alloc] initWithRootViewController:deviceInfo];
    
    self.viewControllers = @[advNav,positionNav,settingNav,deviceInfoPage];
}

@end
