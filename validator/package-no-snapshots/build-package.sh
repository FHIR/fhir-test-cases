# rebuilds the package from its source folder. The order matters: the derived profile has to come before the one it is based on
cd hl7.fhir.test.nosnapshots#0.1.0
tar -cvf hl7.fhir.test.nosnapshots#0.1.0.tar package/package.json package/StructureDefinition-a-derived-patient.json package/StructureDefinition-z-base-patient.json
cd ..
gzip < hl7.fhir.test.nosnapshots#0.1.0/hl7.fhir.test.nosnapshots#0.1.0.tar > hl7.fhir.test.nosnapshots#0.1.0.tgz
rm hl7.fhir.test.nosnapshots#0.1.0/hl7.fhir.test.nosnapshots#0.1.0.tar
