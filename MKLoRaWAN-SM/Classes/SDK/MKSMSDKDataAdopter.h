//
//  MKSMSDKDataAdopter.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "MKSMSDKNormalDefines.h"

NS_ASSUME_NONNULL_BEGIN

@interface MKSMSDKDataAdopter : NSObject

+ (NSString *)lorawanRegionString:(mk_sm_loraWanRegion)region;

+ (NSString *)fetchTxPower:(mk_sm_txPower)txPower;

/// 实际值转换为0dBm、4dBm等
/// @param content content
+ (NSString *)fetchTxPowerValueString:(NSString *)content;

/// 过滤的mac列表
/// @param content content
+ (NSArray <NSString *>*)parseFilterMacList:(NSString *)content;

/// 过滤的Adv Name列表
/// @param contentList contentList
+ (NSArray <NSString *>*)parseFilterAdvNameList:(NSArray <NSData *>*)contentList;

/// 过滤的url
/// @param contentList contentList
+ (NSString *)parseFilterUrlContent:(NSArray <NSData *>*)contentList;

/// 将协议中的数值对应到原型中去
/// @param other 协议中的数值
+ (NSString *)parseOtherRelationship:(NSString *)other;

/// 解析Other当前过滤条件列表
/// @param content content
+ (NSArray *)parseOtherFilterConditionList:(NSString *)content;

+ (NSString *)parseOtherRelationshipToCmd:(mk_sm_filterByOther)relationship;

+ (BOOL)isConfirmRawFilterProtocol:(id <mk_sm_BLEFilterRawDataProtocol>)protocol;

@end

NS_ASSUME_NONNULL_END
