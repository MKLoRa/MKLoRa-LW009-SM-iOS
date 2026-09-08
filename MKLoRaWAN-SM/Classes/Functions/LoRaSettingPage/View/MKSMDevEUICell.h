//
//  MKSMDevEUICell.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2026/9/8.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import <MKBaseModuleLibrary/MKBaseCell.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMDevEUICellModel : NSObject

@property (nonatomic, copy)NSString *devEUI;

@end

@interface MKSMDevEUICell : MKBaseCell

@property (nonatomic, strong)MKSMDevEUICellModel *dataModel;

+ (MKSMDevEUICell *)initCellWithTableView:(UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
