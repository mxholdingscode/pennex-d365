USE [AxDB]
GO

/****** Object:  StoredProcedure [dbo].[Accellos_Shipment_Get_Address]    Script Date: 1/23/2015 3:19:57 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROC [dbo].[Accellos_Shipment_Get_Address] @SALESORDER VARCHAR(20),@DataAreaId VARCHAR(4),@AddressType varchar(4),@SITEWHS varchar(10),
@NAME VARCHAR(50) OUTPUT, @ADDR1 VARCHAR(50) OUTPUT, @ADDR2 VARCHAR(50) OUTPUT, @CITY VARCHAR(20) OUTPUT, @STATE VARCHAR(5) OUTPUT,@ZIP VARCHAR(15) OUTPUT,
@COUNTRY VARCHAR(20) OUTPUT, @ATTN VARCHAR(100) OUTPUT, @PHONE VARCHAR(25) OUTPUT

AS

BEGIN
      SET NOCOUNT ON
      
      if @AddressType = 'SHIP' 
                  select top 1 @NAME = LocationName, @ADDR1 = Address, @ADDR2 = Street, @CITY = City, @STATE = State,@ZIP = ZipCode, @COUNTRY = CountryRegionId from SALESTABLE INNER JOIN LogisticsPostalAddressView ON SalesTable.DeliveryPostalAddress = LogisticsPostalAddressView.PostalAddressRecId
                        where SALESID = @SALESORDER and DATAAREAID = @DataAreaId


      --currently not doing bill to address since we have no way of knowing if we will get it right
      --else if @AddressType = 'BILL' 
                  --select INVOICEACCOUNT from SALESTABLE   where SALESID = @SALESORDER and DATAAREAID = @DataAreId             
                  
      else if @AddressType = 'WHS' 
      select top 1 @NAME = DESCRIPTION, @ADDR1 = STREET, @CITY = CITY, @STATE = STATE, @ZIP = ZIPCODE, @COUNTRY = COUNTRYREGIONID from InventLocation inner join InventLocationLogisticsLocation on InventLocationLogisticsLocation.InventLocation = InventLocation.RecID 
			inner join InventLocationLogisticsLocationRole on 
			InventLocationLogisticsLocationRole.LocationLogisticsLocation = InventLocationLogisticsLocation.RecID inner join LogisticsPostalAddress ON 
			InventLocationLogisticsLocation.Location = LogisticsPostalAddress.Location inner join LOGISTICSLOCATION ON LOGISTICSPOSTALADDRESS.LOCATION = LOGISTICSLOCATION.RECID where 
				  InventLocationLogisticsLocationRole.LocationRole = (select top 1 RecId from LogisticsLocationRole where TYPE = 2) AND
				  INVENTLOCATION.INVENTLOCATIONID = @SITEWHS and INVENTLOCATION.DATAAREAID = @DataAreaId
            
      else if @AddressType = 'SITE' 
		  select top 1 @NAME = DESCRIPTION, @ADDR1 = STREET, @CITY = CITY, @STATE = STATE, @ZIP = ZIPCODE, @COUNTRY = COUNTRYREGIONID from InventSite inner join InventSiteLogisticsLocation on InventSiteLogisticsLocation.Site = InventSite.RecID 
			inner join InventSiteLogisticsLocationRole on 
			InventSiteLogisticsLocationRole.SiteLogisticsLocation = InventSiteLogisticsLocation.RecID inner join LogisticsPostalAddress ON 
			InventSiteLogisticsLocation.Location = LogisticsPostalAddress.Location inner join LOGISTICSLOCATION ON LOGISTICSPOSTALADDRESS.LOCATION = LOGISTICSLOCATION.RECID where 
				  InventSiteLogisticsLocationRole.LocationRole = (select top 1 RecId from LogisticsLocationRole where TYPE = 2) AND
				  INVENTSITE.SITEID = @SITEWHS and INVENTSITE.DATAAREAID = @DataAreaId
                  
      --else if @AddressType = 'MARK' 

END

GO

