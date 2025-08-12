USE [AxDB]
GO

/****** Object:  StoredProcedure [dbo].[Accellos_Shipment_Get_ShipMethod]    Script Date: 1/23/2015 3:20:13 PM ******/
SET ANSI_NULLS OFF
GO

SET QUOTED_IDENTIFIER OFF
GO


CREATE PROC [dbo].[Accellos_Shipment_Get_ShipMethod] @ShipMethod VARCHAR(10), @DataAreId VARCHAR(4),  @CustAccount VARCHAR(20), @Module varchar(20) = 'AR',
      @SCAC varchar(80) OUTPUT, @CarrierName varchar(80) OUTPUT, @CarrierType varchar(10) OUTPUT, @PaymentMethod varchar(10) OUTPUT, @DESC varchar(60) output
AS
      
BEGIN
      SET NOCOUNT ON

      SELECT @SCAC = OUTBOUNDSCAC,@CarrierName = OUTBOUNDCARRIERNAME,@CarrierType = CARRIERTYPE,@PaymentMethod = PAYMENTMETHOD
            FROM TCSHIPMETHODXREF WHERE SHIPPINGMETHOD = @ShipMethod and COMPANYID = @DataAreId and TCMODULE = @Module and CUSTOMERID = @CustAccount

      if @@ROWCOUNT = 0
            SELECT @SCAC = OUTBOUNDSCAC,@CarrierName = OUTBOUNDCARRIERNAME,@CarrierType = CARRIERTYPE,@PaymentMethod = PAYMENTMETHOD
                  FROM TCSHIPMETHODXREF WHERE SHIPPINGMETHOD = @ShipMethod and COMPANYID = @DataAreId and TCMODULE = @Module and CUSTOMERID = ''

      SELECT @DESC = TXT from DLVMODE where CODE = @ShipMethod

END

GO

