//
//  MKSMAboutModel.m
//  MKLoRaWAN-SM
//

#import "MKSMAboutModel.h"

#import "MKMacroDefines.h"

@implementation MKSMAboutModel

@synthesize appName = _appName;

@synthesize appVersionLabel = _appVersionLabel;

@synthesize firmwareLabel = _firmwareLabel;

- (NSString *)appName {
    return @"LW009";
}

- (NSString *)appVersionLabel {
    return [@"APP Version:" stringByAppendingString:kAppVersion];
}

- (NSString *)firmwareLabel {
    return @"FW Version:V1.0";
}

- (UIImage *)aboutIcon {
    return LOADICON(@"MKLoRaWAN-SM", @"MKSMAboutModel", @"sm_aboutIcon.png");
}

- (UIImage *)bottomIcon {
    return LOADICON(@"MKLoRaWAN-SM", @"MKSMAboutModel", @"sm_aboutBottomIcon.png");
}

@end
