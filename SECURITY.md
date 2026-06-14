# Security Assessment Report

Generated from Slither static analysis.

## Output of Slither in JSON

Command: slither . --json slither-out.json

Output: [slither-out.json](slither-out.json)

## Executive Summary

- Total findings: **47**

- High: **1**

- Medium: **9**

- Low: **1**

- Informational: **36**

- Optimization: **0**

## Findings Summary

| Finding | Severity | Confidence |
| - | - | - |
| incorrect-exp | High | Medium |
| divide-before-multiply | Medium | Medium |
| divide-before-multiply | Medium | Medium |
| divide-before-multiply | Medium | Medium |
| divide-before-multiply | Medium | Medium |
| divide-before-multiply | Medium | Medium |
| divide-before-multiply | Medium | Medium |
| divide-before-multiply | Medium | Medium |
| divide-before-multiply | Medium | Medium |
| divide-before-multiply | Medium | Medium |
| timestamp | Low | Medium |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| assembly | Informational | High |
| pragma | Informational | High |
| solc-version | Informational | High |
| solc-version | Informational | High |
| solc-version | Informational | High |
| solc-version | Informational | High |
| solc-version | Informational | High |
| too-many-digits | Informational | Medium |
| too-many-digits | Informational | Medium |
| too-many-digits | Informational | Medium |
| too-many-digits | Informational | Medium |
| too-many-digits | Informational | Medium |
| too-many-digits | Informational | Medium |


## Findings Review Matrix

Nota: Muchos finding se repiten varias veces y se tratan del mismo error por lo cual se analizaron una sola vez.

Al final de este documento, se encuentra un ANEXO con el detalle de cada Finding encontrado por Slither.

| Finding | Origen | Severidad | Confidence (¿REAL?) | Descripción | Cómo lo arreglé / por qué es false positive |
| - | - | - | - | - | - |
| timestamp | Contrato propio | Low | Medium | AcademicCredentials.revoke(uint256,string) (src/AcademicCredentials.sol\#98-104) uses timestamp for comparisons 	Dangerous comparisons: 	- require(bool,string)(credentials\[tokenI... | Falso positivo de Slither. Dentro del struct credential se utiliza un atributo issueDate = block.timestamp que se carga durante la emisión del certificado. No existe en el código otra asignación de datos tipo timestamp |
| pragma | Contrato propio | Informational | High | 6 different versions of Solidity are used: 	- Version constraint ^0.8.20 is used by: 		-^0.8.20 (lib/openzeppelin-contracts/contracts/access/AccessControl.sol\#4) 		-^0.8.20 (lib... | Si bien, el error detectado es real (confidence High), la severidad es informacional. Se considera que se trata de un problema con las versiones de las dependencias de solidity. |
| solc-version | Contrato propio | Informational | High | Version constraint ^0.8.20 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) 	- VerbatimInvalidDeduplication 	- FullInlinerNonExpressionSplitArg... | En este caso, se indica que el compilador de solidity utilizado presenta bugs conocidos. Se podría mitigar utilizando un compilador más reciente. |
| incorrect-exp | Dependencia externa | High | Medium | Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) has bitwise-xor operator ^ instead of the exponentiation operator \*\*:  	 ... | De acuerdo a lo que se pudo investigar. Se trata de un falso positivo ya que **el código es correcto.** La función `mulDiv()` de OpenZeppelin implementa el algoritmo de inversión modular utilizado para realizar divisiones de precisión completa (`x \* y / denominator`) evitando overflow. En ese algoritmo el operador XOR (`^`) se utiliza intencionalmente como parte del cálculo inicial de una aproximación del inverso modular.  |
| divide-before-multiply | Dependencia externa | Medium | Medium | Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: 	- denominator = d... | Falso positivo. Corresponde a la implementación oficial de OpenZeppelin de Math.mulDiv(), diseñada para realizar multiplicación y división de precisión completa mediante aritmética de 512 bits. La operación observada forma parte del algoritmo matemático y no implica pérdida de precisión. |
| assembly | Dependencia externa | Informational | High | Strings.toChecksumHexString(address) (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#108-126) uses assembly 	- INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Str... | No constituye una vulnerabilidad. Corresponde al uso intencional de inline assembly en la implementación oficial de OpenZeppelin para optimización de rendimiento y gas. |
| too-many-digits | Dependencia externa | Informational | Medium | Math.log2(uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#619-658) uses literals with too many digits: 	- r = r | byte(uint256,uint256)(x \>\> r,0x000001010202... | Falso positivo. Corresponde a constantes matemáticas precalculadas utilizadas por la implementación oficial de OpenZeppelin en Math.sol. No representa un problema de seguridad ni de funcionamiento. |


## Checklist Obligatorio

| **Check** | **Verificado (sí/no)** | **Observación** |
| - | - | - |
| Solidity 0.8.20+ (overflow protection nativa) | Sí | pragma solidity ^0.8.20; |
| AccessControl correctamente aplicado | Sí | Se implementa, además del rol DEFAULT\_ADMIN\_ROLE, el rol ISSUER\_ROLE. Se crean métodos para otorgar y rovocar el rol ISSUER (solo lo puede hacer el DEFAULT\_ADMIN\_ROLE). |
| Eventos en TODA mutación de estado | Sí | -- event CredentialIssued(address indexed student, uint256 indexed tokenId, string degreeName, bytes32 studentNameHash);     event CredentialRevoked(uint256 indexed tokenId, address indexed by, string reason);     event IssuerGranted(address indexed account, address indexed by);     event IssuerRevoked(address indexed account, address indexed by); |
| Validación de inputs (no permitir address(0), tokenId duplicado, hash vacío) | Sí | Se validan que las direcciones no sean iguales a address(0). Se valida que al emitir un token no se duplique. Se valida que los hashes de studentNameHash y documentHash sean distintos de bytes32(0) |
| Soulbound implementado correctamente | Sí | Se extiende y adapta el método \_update para implementar el soulbound |
| No hay selfdestruct, delegatecall a addresses arbitrarias, ni tx.origin en checks de auth | Sí | No se observan implementaciones de selfdestruct, ni de delegatecall. Tampoco se utilizan líneas de código similares a require(tx.origin == owner) en controles de autorización. |
| El documentHash es bytes32 (no string — gas + integridad) | Sí | Struct Credential \{         string degreeName;       // "Licenciatura en Sistemas de Información"         bytes32 studentNameHash; // keccak256(nombre completo + DNI) — privacidad         uint256 issueDate;       // timestamp de emisión         **bytes32 documentHash; **   // keccak256 del PDF original del título         bool active;             // false si fue revocado     \} |


## ANÁLISIS PROPIO

**¿Qué pasa si el rector pierde la wallet del DEFAULT\_ADMIN\_ROLE? ¿Cómo se recupera el sistema?**

La disponibilidad administrativa del sistema depende de cómo se implemente el control de acceso en el smart contract. Si en el constructor del contrato se establece que la dirección que realiza el despliegue es la única que posee el rol DEFAULT\_ADMIN\_ROLE y no se implementan funciones para delegar o asignar nuevos administradores, el sistema podría continuar operando mientras existan cuentas con el rol ISSUER\_ROLE habilitadas para emitir credenciales. Sin embargo, ante la pérdida de la clave privada de la cuenta administradora original, no sería posible gestionar nuevos roles ni modificar la configuración administrativa del contrato.

En ese escenario, una alternativa sería desplegar un nuevo contrato con una nueva cuenta administradora. No obstante, los SBTs ya emitidos permanecerían asociados al contrato original y seguirían existiendo en la blockchain, por lo que el sistema quedaría fragmentado entre contratos antiguos y nuevos.

Para mitigar este riesgo, una opción recomendable es utilizar un patrón proxy, separando la lógica de negocio del storage del contrato. Mediante este enfoque, el contrato del storage conserva los datos y los SBTs emitidos, mientras que la lógica puede actualizarse mediante un nuevo contrato de implementación. Esto permitiría reemplazar el contrato manteniendo la lógica del negocio e incorporar una nueva cuenta administradora sin afectar las credenciales ya emitidas ni el estado del sistema.

Como alternativa más simple, aunque menos flexible y robusta, podría incorporarse una función para asignar el rol DEFAULT\_ADMIN\_ROLE, restringida exclusivamente a cuentas que ya posean dicho rol. De esta forma, por ejemplo, el rector podría otorgar el rol de administrador al vicerrector como mecanismo de contingencia. Sin embargo, esta solución sigue dependiendo de que exista al menos una cuenta administradora activa y no resuelve otros problemas de actualización o mantenimiento del contrato.

Por estas razones, el uso de un patrón proxy para el despliegue y administración de los contratos se considera la alternativa más adecuada para garantizar la continuidad operativa y la capacidad de recuperación ante la pérdida de credenciales administrativas.

**¿Qué pasa si una wallet con ISSUER\_ROLE se compromete? ¿Cuántos títulos truchos se pueden emitir antes de detectarlo?**

Si una cuenta con el rol ISSUER\_ROLE se viera comprometida, un atacante podría emitir credenciales académicas fraudulentas hasta que el incidente fuera detectado y el rol correspondiente revocado. En consecuencia, podrían registrarse en la blockchain títulos o certificados no autorizados por la institución.

No obstante, la emisión de una credencial en la blockchain no implica necesariamente la validez del documento académico asociado. Los certificados en formato PDF continuarían requiriendo las firmas digitales de las autoridades competentes de la universidad. Por ello, un tercero que verifique la validez de dichas firmas podría detectar que el documento presentado no fue efectivamente emitido por la institución.

Adicionalmente, dado que todas las emisiones quedan registradas de manera inmutable en la blockchain, existe trazabilidad completa sobre las credenciales emitidas por cada dirección autorizada. Una vez identificada la cuenta comprometida, la universidad podría revocar tanto el rol del emisor como las credenciales fraudulentas emitidas desde dicha dirección.

Para reducir la probabilidad y el impacto de este tipo de incidentes, podrían implementarse las siguientes medidas de mitigación:


- Incorporar en la aplicación un mecanismo de validación de firmas digitales de los documentos PDF, complementado con una verificación que compruebe la existencia en la blockchain de una credencial asociada al hash criptográfico del documento. De esta manera, aun cuando una cuenta emisora se encuentre comprometida, resultaría considerablemente más difícil generar certificados fraudulentos que superen simultáneamente las verificaciones de firma digital y de registro en la blockchain.

- Implementar segundo factor de autenticación para las cuentas emisoras, por ejemplo mediante contraseñas de un solo uso (OTP). Esto añade una capa adicional de protección frente al robo o filtración de credenciales de acceso.

- Utilizar billeteras institucionales con capacidades de recuperación, multifirma o validación por múltiples actores, reduciendo la dependencia de una única clave privada para la emisión de credenciales académicas. 

**¿Qué pasa si emiten una credencial por error (al alumno equivocado, con datos errados)? ¿Cómo se corrige sin perder trazabilidad?**

Se puede adoptar el mismo esquema que se aplica cuando un título, en papel moneda, se emite con datos errados. En estos casos, el cartón o papel moneda se anula. De la misma manera, haciendo la analogía, los títulos en papel equivalen a los SBT. Si se emite un SBT por error a un destinatario que no corresponde, o con datos errados, se debería revocar y emitir un nuevo SBT al egresado correspondiente y/o con los datos correctos.

El SBT (Soulbound Token) permanece registrado de forma permanente en la blockchain. En caso de revocación, su estado se actualiza a inactivo (false). Como consecuencia, dicho SBT no puede ser reutilizado para asignar una nueva credencial a otro egresado, preservando la trazabilidad y evitando posibles ambigüedades o reutilizaciones indebidas.

**¿Qué riesgo hay en el front-running (alguien ve la tx en la mempool y…)?**

El riesgo radica en que el front-running podría ver los parámetros en la transacción, por ejemplo durante la emisión de un SBT.

Tanto el nombre del estudiante como el pdf están hasheados por lo que serían indescifrables por parte del front-running. Sin embago, el metadata alojado en IPFS si puede ser accedido, por lo cual es importante que el mismo no tenga datos personales ni de carácter privado/confidencial.

**Privacidad: el studentNameHash es público. ¿Se puede hacer ataque de diccionario contra él?**

El atributo studentNameHash podría ser susceptible a ataques de diccionario si se genera mediante funciones hash criptográficas aplicadas directamente sobre nombre completo y el número de documento del egresado. Un atacante podría construir diccionarios de nombres y apellidos frecuentes, complementados con rangos de números de documento correspondientes a determinadas franjas etarias, y calcular los hashes resultantes hasta encontrar coincidencias con los valores almacenados en la blockchain.

Una medida de mitigación básica consiste en incorporar un valor aleatorio (salt) durante el cálculo del hash. Sin embargo, esto impacta en la verificación ya que implica el diseño de mecanismos más complejo si un tercero deseara validar la identidad del egresado.

## ANEXO: Detailed Findings

### 1. incorrect-exp

**Severity:** High  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) has bitwise-xor operator ^ instead of the exponentiation operator \*\*: - inverse = (3 \* denominator) ^ 2 (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#259)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **inverse = (3 \* denominator) ^ 2** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:259) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) has bitwise-xor operator ^ instead of the exponentiation operator \*\*: - [inverse = (3 \* denominator) ^ 2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L259)


### 2. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: - denominator = denominator / twos (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#244) - inverse = (3 \* denominator) ^ 2 (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#259)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **denominator = denominator / twos** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:244) \[Dependencia\]

- **inverse = (3 \* denominator) ^ 2** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:259) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) performs a multiplication on the result of a division: - [denominator = denominator / twos](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L244) - [inverse = (3 \* denominator) ^ 2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L259)


### 3. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: - low = low / twos (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#247) - result = low \* inverse (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#274)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **low = low / twos** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:247) \[Dependencia\]

- **result = low \* inverse** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:274) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) performs a multiplication on the result of a division: - [low = low / twos](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L247) - [result = low \* inverse](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L274)


### 4. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: - denominator = denominator / twos (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#244) - inverse \*= 2 - denominator \* inverse (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#265)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **denominator = denominator / twos** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:244) \[Dependencia\]

- \**inverse = 2 - denominator \* inverse* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:265) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) performs a multiplication on the result of a division: - [denominator = denominator / twos](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L244) - [inverse \*= 2 - denominator \* inverse](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L265)


### 5. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.invMod(uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#317-363) performs a multiplication on the result of a division: - quotient = gcd / remainder (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#339) - (gcd,remainder) = (remainder,gcd - remainder \* quotient) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#341-348)

#### Affected Elements

- **invMod** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:317) \[Dependencia\]

- **quotient = gcd / remainder** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:339) \[Dependencia\]

- **(gcd,remainder) = (remainder,gcd - remainder \* quotient)** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:341) \[Dependencia\]

#### Slither Details

[Math.invMod(uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L317-L363) performs a multiplication on the result of a division: - [quotient = gcd / remainder](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L339) - [(gcd,remainder) = (remainder,gcd - remainder \* quotient)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L341-L348)


### 6. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: - denominator = denominator / twos (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#244) - inverse \*= 2 - denominator \* inverse (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#264)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **denominator = denominator / twos** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:244) \[Dependencia\]

- \**inverse = 2 - denominator \* inverse* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:264) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) performs a multiplication on the result of a division: - [denominator = denominator / twos](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L244) - [inverse \*= 2 - denominator \* inverse](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L264)


### 7. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: - denominator = denominator / twos (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#244) - inverse \*= 2 - denominator \* inverse (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#266)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **denominator = denominator / twos** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:244) \[Dependencia\]

- \**inverse = 2 - denominator \* inverse* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:266) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) performs a multiplication on the result of a division: - [denominator = denominator / twos](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L244) - [inverse \*= 2 - denominator \* inverse](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L266)


### 8. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: - denominator = denominator / twos (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#244) - inverse \*= 2 - denominator \* inverse (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#267)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **denominator = denominator / twos** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:244) \[Dependencia\]

- \**inverse = 2 - denominator \* inverse* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:267) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) performs a multiplication on the result of a division: - [denominator = denominator / twos](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L244) - [inverse \*= 2 - denominator \* inverse](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L267)


### 9. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: - denominator = denominator / twos (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#244) - inverse \*= 2 - denominator \* inverse (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#263)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **denominator = denominator / twos** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:244) \[Dependencia\]

- \**inverse = 2 - denominator \* inverse* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:263) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) performs a multiplication on the result of a division: - [denominator = denominator / twos](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L244) - [inverse \*= 2 - denominator \* inverse](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L263)


### 10. divide-before-multiply

**Severity:** Medium  
**Confidence:** Medium

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) performs a multiplication on the result of a division: - denominator = denominator / twos (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#244) - inverse \*= 2 - denominator \* inverse (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#268)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- **denominator = denominator / twos** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:244) \[Dependencia\]

- \**inverse = 2 - denominator \* inverse* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:268) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) performs a multiplication on the result of a division: - [denominator = denominator / twos](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L244) - [inverse \*= 2 - denominator \* inverse](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L268)


### 11. timestamp

**Severity:** Low  
**Confidence:** Medium

#### Description

AcademicCredentials.revoke(uint256,string) (src/AcademicCredentials.sol\#98-104) uses timestamp for comparisons Dangerous comparisons: - require(bool,string)(credentials\[tokenId\].active,Credential already revoked) (src/AcademicCredentials.sol\#100)

#### Affected Elements

- **revoke** (src/AcademicCredentials.sol:98) \[Contrato\]

- **require(bool,string)(credentials\[tokenId\].active,Credential already revoked)** (src/AcademicCredentials.sol:100) \[Contrato\]

#### Slither Details

[AcademicCredentials.revoke(uint256,string)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/src/AcademicCredentials.sol#L98-L104) uses timestamp for comparisons Dangerous comparisons: - [require(bool,string)(credentials\[tokenId\].active,Credential already revoked)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/src/AcademicCredentials.sol#L100)


### 12. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Strings.toChecksumHexString(address) (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#108-126) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#113-115)

#### Affected Elements

- **toChecksumHexString** (lib/openzeppelin-contracts/contracts/utils/Strings.sol:108) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Strings.sol:113) \[Dependencia\]

#### Slither Details

[Strings.toChecksumHexString(address)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L108-L126) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L113-L115)


### 13. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.tryMul(uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#73-84) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#76-80)

#### Affected Elements

- **tryMul** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:73) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:76) \[Dependencia\]

#### Slither Details

[Math.tryMul(uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L73-L84) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L76-L80)


### 14. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.\_zeroBytes(bytes) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#478-490) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#482-484)

#### Affected Elements

- **\_zeroBytes** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:478) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:482) \[Dependencia\]

#### Slither Details

[Math.\_zeroBytes(bytes)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L478-L490) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L482-L484)


### 15. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.mul512(uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#37-46) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#41-45)

#### Affected Elements

- **mul512** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:37) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:41) \[Dependencia\]

#### Slither Details

[Math.mul512(uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L37-L46) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L41-L45)


### 16. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.mulDiv(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#206-277) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#229-236) - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#242-251)

#### Affected Elements

- **mulDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:206) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:229) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:242) \[Dependencia\]

#### Slither Details

[Math.mulDiv(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L206-L277) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L229-L236) - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L242-L251)


### 17. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.add512(uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#25-30) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#26-29)

#### Affected Elements

- **add512** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:25) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:26) \[Dependencia\]

#### Slither Details

[Math.add512(uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L25-L30) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L26-L29)


### 18. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Bytes.\_unsafeReadBytesOffset(bytes,uint256) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#323-328) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#325-327)

#### Affected Elements

- **\_unsafeReadBytesOffset** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:323) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:325) \[Dependencia\]

#### Slither Details

[Bytes.\_unsafeReadBytesOffset(bytes,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L323-L328) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L325-L327)


### 19. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

SafeCast.toUint(bool) (lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol\#1157-1161) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol\#1158-1160)

#### Affected Elements

- **toUint** (lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol:1157) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol:1158) \[Dependencia\]

#### Slither Details

[SafeCast.toUint(bool)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol#L1157-L1161) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol#L1158-L1160)


### 20. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.tryModExp(bytes,bytes,bytes) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#451-473) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#463-472)

#### Affected Elements

- **tryModExp** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:451) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:463) \[Dependencia\]

#### Slither Details

[Math.tryModExp(bytes,bytes,bytes)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L451-L473) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L463-L472)


### 21. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Bytes.concat(bytes\[\]) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#183-203) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#194-196)

#### Affected Elements

- **concat** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:183) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:194) \[Dependencia\]

#### Slither Details

[Bytes.concat(bytes\[\])](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L183-L203) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L194-L196)


### 22. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.tryModExp(uint256,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#411-435) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#413-434)

#### Affected Elements

- **tryModExp** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:411) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:413) \[Dependencia\]

#### Slither Details

[Math.tryModExp(uint256,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L411-L435) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L413-L434)


### 23. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Panic.panic(uint256) (lib/openzeppelin-contracts/contracts/utils/Panic.sol\#50-56) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Panic.sol\#51-55)

#### Affected Elements

- **panic** (lib/openzeppelin-contracts/contracts/utils/Panic.sol:50) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Panic.sol:51) \[Dependencia\]

#### Slither Details

[Panic.panic(uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Panic.sol#L50-L56) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Panic.sol#L51-L55)


### 24. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.log2(uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#619-658) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#655-657)

#### Affected Elements

- **log2** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:619) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:655) \[Dependencia\]

#### Slither Details

[Math.log2(uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L619-L658) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L655-L657)


### 25. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Bytes.slice(bytes,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#86-98) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#93-95)

#### Affected Elements

- **slice** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:86) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:93) \[Dependencia\]

#### Slither Details

[Bytes.slice(bytes,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L86-L98) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L93-L95)


### 26. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Strings.toString(uint256) (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#42-60) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#47-49) - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#52-54)

#### Affected Elements

- **toString** (lib/openzeppelin-contracts/contracts/utils/Strings.sol:42) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Strings.sol:47) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Strings.sol:52) \[Dependencia\]

#### Slither Details

[Strings.toString(uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L42-L60) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L47-L49) - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L52-L54)


### 27. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.tryMod(uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#102-110) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#105-108)

#### Affected Elements

- **tryMod** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:102) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:105) \[Dependencia\]

#### Slither Details

[Math.tryMod(uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L102-L110) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L105-L108)


### 28. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Strings.\_unsafeWriteBytesOffset(bytes,uint256,bytes1) (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#526-531) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#528-530)

#### Affected Elements

- **\_unsafeWriteBytesOffset** (lib/openzeppelin-contracts/contracts/utils/Strings.sol:526) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Strings.sol:528) \[Dependencia\]

#### Slither Details

[Strings.\_unsafeWriteBytesOffset(bytes,uint256,bytes1)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L526-L531) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L528-L530)


### 29. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Math.tryDiv(uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#89-97) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#92-95)

#### Affected Elements

- **tryDiv** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:89) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:92) \[Dependencia\]

#### Slither Details

[Math.tryDiv(uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L89-L97) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L92-L95)


### 30. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Bytes.splice(bytes,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#117-129) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#123-126)

#### Affected Elements

- **splice** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:117) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:123) \[Dependencia\]

#### Slither Details

[Bytes.splice(bytes,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L117-L129) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L123-L126)


### 31. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

ERC721Utils.checkOnERC721Received(address,address,address,uint256,bytes) (lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol\#25-49) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol\#43-45)

#### Affected Elements

- **checkOnERC721Received** (lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol:25) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol:43) \[Dependencia\]

#### Slither Details

[ERC721Utils.checkOnERC721Received(address,address,address,uint256,bytes)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol#L25-L49) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol#L43-L45)


### 32. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Bytes.toNibbles(bytes) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#210-245) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#211-244)

#### Affected Elements

- **toNibbles** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:210) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:211) \[Dependencia\]

#### Slither Details

[Bytes.toNibbles(bytes)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L210-L245) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L211-L244)


### 33. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Bytes.replace(bytes,uint256,bytes,uint256,uint256) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#154-172) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#167-169)

#### Affected Elements

- **replace** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:154) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:167) \[Dependencia\]

#### Slither Details

[Bytes.replace(bytes,uint256,bytes,uint256,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L154-L172) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L167-L169)


### 34. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Strings.\_unsafeReadBytesOffset(bytes,uint256) (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#513-518) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#515-517)

#### Affected Elements

- **\_unsafeReadBytesOffset** (lib/openzeppelin-contracts/contracts/utils/Strings.sol:513) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Strings.sol:515) \[Dependencia\]

#### Slither Details

[Strings.\_unsafeReadBytesOffset(bytes,uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L513-L518) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L515-L517)


### 35. assembly

**Severity:** Informational  
**Confidence:** High

#### Description

Strings.escapeJSON(string) (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#461-505) uses assembly - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#468-470) - INLINE ASM (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#499-502)

#### Affected Elements

- **escapeJSON** (lib/openzeppelin-contracts/contracts/utils/Strings.sol:461) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Strings.sol:468) \[Dependencia\]

- \*\*\*\* (lib/openzeppelin-contracts/contracts/utils/Strings.sol:499) \[Dependencia\]

#### Slither Details

[Strings.escapeJSON(string)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L461-L505) uses assembly - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L468-L470) - [INLINE ASM](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L499-L502)


### 36. pragma

**Severity:** Informational  
**Confidence:** High

#### Description

6 different versions of Solidity are used: - Version constraint ^0.8.20 is used by: -^0.8.20 (lib/openzeppelin-contracts/contracts/access/AccessControl.sol\#4) -^0.8.20 (lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol\#4) -^0.8.20 (lib/openzeppelin-contracts/contracts/utils/Context.sol\#4) -^0.8.20 (lib/openzeppelin-contracts/contracts/utils/Panic.sol\#4) -^0.8.20 (lib/openzeppelin-contracts/contracts/utils/introspection/ERC165.sol\#4) -^0.8.20 (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#4) -^0.8.20 (lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol\#5) -^0.8.20 (lib/openzeppelin-contracts/contracts/utils/math/SignedMath.sol\#4) -^0.8.20 (src/AcademicCredentials.sol\#2) - Version constraint \>=0.8.4 is used by: -\>=0.8.4 (lib/openzeppelin-contracts/contracts/access/IAccessControl.sol\#4) -\>=0.8.4 (lib/openzeppelin-contracts/contracts/interfaces/draft-IERC6093.sol\#4) - Version constraint \>=0.4.16 is used by: -\>=0.4.16 (lib/openzeppelin-contracts/contracts/interfaces/IERC165.sol\#4) -\>=0.4.16 (lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol\#4) - Version constraint \>=0.6.2 is used by: -\>=0.6.2 (lib/openzeppelin-contracts/contracts/interfaces/IERC4906.sol\#4) -\>=0.6.2 (lib/openzeppelin-contracts/contracts/interfaces/IERC721.sol\#4) -\>=0.6.2 (lib/openzeppelin-contracts/contracts/token/ERC721/IERC721.sol\#4) -\>=0.6.2 (lib/openzeppelin-contracts/contracts/token/ERC721/extensions/IERC721Metadata.sol\#4) - Version constraint ^0.8.24 is used by: -^0.8.24 (lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol\#4) -^0.8.24 (lib/openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721URIStorage.sol\#4) -^0.8.24 (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#4) -^0.8.24 (lib/openzeppelin-contracts/contracts/utils/Strings.sol\#4) - Version constraint \>=0.5.0 is used by: -\>=0.5.0 (lib/openzeppelin-contracts/contracts/token/ERC721/IERC721Receiver.sol\#4)

#### Affected Elements

- **^0.8.20** (lib/openzeppelin-contracts/contracts/access/AccessControl.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/Context.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/Panic.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/introspection/ERC165.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol:5) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/math/SignedMath.sol:4) \[Dependencia\]

- **^0.8.20** (src/AcademicCredentials.sol:2) \[Contrato\]

- **\>=0.8.4** (lib/openzeppelin-contracts/contracts/access/IAccessControl.sol:4) \[Dependencia\]

- **\>=0.8.4** (lib/openzeppelin-contracts/contracts/interfaces/draft-IERC6093.sol:4) \[Dependencia\]

- **\>=0.4.16** (lib/openzeppelin-contracts/contracts/interfaces/IERC165.sol:4) \[Dependencia\]

- **\>=0.4.16** (lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol:4) \[Dependencia\]

- **\>=0.6.2** (lib/openzeppelin-contracts/contracts/interfaces/IERC4906.sol:4) \[Dependencia\]

- **\>=0.6.2** (lib/openzeppelin-contracts/contracts/interfaces/IERC721.sol:4) \[Dependencia\]

- **\>=0.6.2** (lib/openzeppelin-contracts/contracts/token/ERC721/IERC721.sol:4) \[Dependencia\]

- **\>=0.6.2** (lib/openzeppelin-contracts/contracts/token/ERC721/extensions/IERC721Metadata.sol:4) \[Dependencia\]

- **^0.8.24** (lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol:4) \[Dependencia\]

- **^0.8.24** (lib/openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721URIStorage.sol:4) \[Dependencia\]

- **^0.8.24** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:4) \[Dependencia\]

- **^0.8.24** (lib/openzeppelin-contracts/contracts/utils/Strings.sol:4) \[Dependencia\]

- **\>=0.5.0** (lib/openzeppelin-contracts/contracts/token/ERC721/IERC721Receiver.sol:4) \[Dependencia\]

#### Slither Details

6 different versions of Solidity are used: - Version constraint ^0.8.20 is used by: -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/access/AccessControl.sol#L4) -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol#L4) -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Context.sol#L4) -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Panic.sol#L4) -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/introspection/ERC165.sol#L4) -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L4) -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol#L5) -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/SignedMath.sol#L4) -[^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/src/AcademicCredentials.sol#L2) - Version constraint \>=0.8.4 is used by: -[\>=0.8.4](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/access/IAccessControl.sol#L4) -[\>=0.8.4](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/interfaces/draft-IERC6093.sol#L4) - Version constraint \>=0.4.16 is used by: -[\>=0.4.16](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/interfaces/IERC165.sol#L4) -[\>=0.4.16](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol#L4) - Version constraint \>=0.6.2 is used by: -[\>=0.6.2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/interfaces/IERC4906.sol#L4) -[\>=0.6.2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/interfaces/IERC721.sol#L4) -[\>=0.6.2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/IERC721.sol#L4) -[\>=0.6.2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/extensions/IERC721Metadata.sol#L4) - Version constraint ^0.8.24 is used by: -[^0.8.24](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol#L4) -[^0.8.24](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721URIStorage.sol#L4) -[^0.8.24](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L4) -[^0.8.24](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Strings.sol#L4) - Version constraint \>=0.5.0 is used by: -[\>=0.5.0](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/IERC721Receiver.sol#L4)


### 37. solc-version

**Severity:** Informational  
**Confidence:** High

#### Description

Version constraint \>=0.4.16 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - DirtyBytesArrayToStorage - ABIDecodeTwoDimensionalArrayMemory - KeccakCaching - EmptyByteArrayCopy - DynamicArrayCleanup - ImplicitConstructorCallvalueCheck - TupleAssignmentMultiStackSlotComponents - MemoryArrayCreationOverflow - privateCanBeOverridden - SignedArrayStorageCopy - ABIEncoderV2StorageArrayWithMultiSlotElement - DynamicConstructorArgumentsClippedABIV2 - UninitializedFunctionPointerInConstructor\_0.4.x - IncorrectEventSignatureInLibraries\_0.4.x - ExpExponentCleanup - NestedArrayFunctionCallDecoder - ZeroFunctionSelector. It is used by: - \>=0.4.16 (lib/openzeppelin-contracts/contracts/interfaces/IERC165.sol\#4) - \>=0.4.16 (lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol\#4)

#### Affected Elements

- **\>=0.4.16** (lib/openzeppelin-contracts/contracts/interfaces/IERC165.sol:4) \[Dependencia\]

- **\>=0.4.16** (lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol:4) \[Dependencia\]

#### Slither Details

Version constraint \>=0.4.16 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - DirtyBytesArrayToStorage - ABIDecodeTwoDimensionalArrayMemory - KeccakCaching - EmptyByteArrayCopy - DynamicArrayCleanup - ImplicitConstructorCallvalueCheck - TupleAssignmentMultiStackSlotComponents - MemoryArrayCreationOverflow - privateCanBeOverridden - SignedArrayStorageCopy - ABIEncoderV2StorageArrayWithMultiSlotElement - DynamicConstructorArgumentsClippedABIV2 - UninitializedFunctionPointerInConstructor\_0.4.x - IncorrectEventSignatureInLibraries\_0.4.x - ExpExponentCleanup - NestedArrayFunctionCallDecoder - ZeroFunctionSelector. It is used by: - [\>=0.4.16](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/interfaces/IERC165.sol#L4) - [\>=0.4.16](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol#L4)


### 38. solc-version

**Severity:** Informational  
**Confidence:** High

#### Description

Version constraint \>=0.5.0 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - DirtyBytesArrayToStorage - ABIDecodeTwoDimensionalArrayMemory - KeccakCaching - EmptyByteArrayCopy - DynamicArrayCleanup - ImplicitConstructorCallvalueCheck - TupleAssignmentMultiStackSlotComponents - MemoryArrayCreationOverflow - privateCanBeOverridden - SignedArrayStorageCopy - ABIEncoderV2StorageArrayWithMultiSlotElement - DynamicConstructorArgumentsClippedABIV2 - UninitializedFunctionPointerInConstructor - IncorrectEventSignatureInLibraries - ABIEncoderV2PackedStorage. It is used by: - \>=0.5.0 (lib/openzeppelin-contracts/contracts/token/ERC721/IERC721Receiver.sol\#4)

#### Affected Elements

- **\>=0.5.0** (lib/openzeppelin-contracts/contracts/token/ERC721/IERC721Receiver.sol:4) \[Dependencia\]

#### Slither Details

Version constraint \>=0.5.0 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - DirtyBytesArrayToStorage - ABIDecodeTwoDimensionalArrayMemory - KeccakCaching - EmptyByteArrayCopy - DynamicArrayCleanup - ImplicitConstructorCallvalueCheck - TupleAssignmentMultiStackSlotComponents - MemoryArrayCreationOverflow - privateCanBeOverridden - SignedArrayStorageCopy - ABIEncoderV2StorageArrayWithMultiSlotElement - DynamicConstructorArgumentsClippedABIV2 - UninitializedFunctionPointerInConstructor - IncorrectEventSignatureInLibraries - ABIEncoderV2PackedStorage. It is used by: - [\>=0.5.0](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/IERC721Receiver.sol#L4)


### 39. solc-version

**Severity:** Informational  
**Confidence:** High

#### Description

Version constraint ^0.8.20 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - VerbatimInvalidDeduplication - FullInlinerNonExpressionSplitArgumentEvaluationOrder - MissingSideEffectsOnSelectorAccess. It is used by: - ^0.8.20 (lib/openzeppelin-contracts/contracts/access/AccessControl.sol\#4) - ^0.8.20 (lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol\#4) - ^0.8.20 (lib/openzeppelin-contracts/contracts/utils/Context.sol\#4) - ^0.8.20 (lib/openzeppelin-contracts/contracts/utils/Panic.sol\#4) - ^0.8.20 (lib/openzeppelin-contracts/contracts/utils/introspection/ERC165.sol\#4) - ^0.8.20 (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#4) - ^0.8.20 (lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol\#5) - ^0.8.20 (lib/openzeppelin-contracts/contracts/utils/math/SignedMath.sol\#4) - ^0.8.20 (src/AcademicCredentials.sol\#2)

#### Affected Elements

- **^0.8.20** (lib/openzeppelin-contracts/contracts/access/AccessControl.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/Context.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/Panic.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/introspection/ERC165.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:4) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol:5) \[Dependencia\]

- **^0.8.20** (lib/openzeppelin-contracts/contracts/utils/math/SignedMath.sol:4) \[Dependencia\]

- **^0.8.20** (src/AcademicCredentials.sol:2) \[Contrato\]

#### Slither Details

Version constraint ^0.8.20 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - VerbatimInvalidDeduplication - FullInlinerNonExpressionSplitArgumentEvaluationOrder - MissingSideEffectsOnSelectorAccess. It is used by: - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/access/AccessControl.sol#L4) - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/utils/ERC721Utils.sol#L4) - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Context.sol#L4) - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Panic.sol#L4) - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/introspection/ERC165.sol#L4) - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L4) - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol#L5) - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/SignedMath.sol#L4) - [^0.8.20](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/src/AcademicCredentials.sol#L2)


### 40. solc-version

**Severity:** Informational  
**Confidence:** High

#### Description

Version constraint \>=0.6.2 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - MissingSideEffectsOnSelectorAccess - AbiReencodingHeadOverflowWithStaticArrayCleanup - DirtyBytesArrayToStorage - NestedCalldataArrayAbiReencodingSizeValidation - ABIDecodeTwoDimensionalArrayMemory - KeccakCaching - EmptyByteArrayCopy - DynamicArrayCleanup - MissingEscapingInFormatting - ArraySliceDynamicallyEncodedBaseType - ImplicitConstructorCallvalueCheck - TupleAssignmentMultiStackSlotComponents - MemoryArrayCreationOverflow. It is used by: - \>=0.6.2 (lib/openzeppelin-contracts/contracts/interfaces/IERC4906.sol\#4) - \>=0.6.2 (lib/openzeppelin-contracts/contracts/interfaces/IERC721.sol\#4) - \>=0.6.2 (lib/openzeppelin-contracts/contracts/token/ERC721/IERC721.sol\#4) - \>=0.6.2 (lib/openzeppelin-contracts/contracts/token/ERC721/extensions/IERC721Metadata.sol\#4)

#### Affected Elements

- **\>=0.6.2** (lib/openzeppelin-contracts/contracts/interfaces/IERC4906.sol:4) \[Dependencia\]

- **\>=0.6.2** (lib/openzeppelin-contracts/contracts/interfaces/IERC721.sol:4) \[Dependencia\]

- **\>=0.6.2** (lib/openzeppelin-contracts/contracts/token/ERC721/IERC721.sol:4) \[Dependencia\]

- **\>=0.6.2** (lib/openzeppelin-contracts/contracts/token/ERC721/extensions/IERC721Metadata.sol:4) \[Dependencia\]

#### Slither Details

Version constraint \>=0.6.2 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - MissingSideEffectsOnSelectorAccess - AbiReencodingHeadOverflowWithStaticArrayCleanup - DirtyBytesArrayToStorage - NestedCalldataArrayAbiReencodingSizeValidation - ABIDecodeTwoDimensionalArrayMemory - KeccakCaching - EmptyByteArrayCopy - DynamicArrayCleanup - MissingEscapingInFormatting - ArraySliceDynamicallyEncodedBaseType - ImplicitConstructorCallvalueCheck - TupleAssignmentMultiStackSlotComponents - MemoryArrayCreationOverflow. It is used by: - [\>=0.6.2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/interfaces/IERC4906.sol#L4) - [\>=0.6.2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/interfaces/IERC721.sol#L4) - [\>=0.6.2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/IERC721.sol#L4) - [\>=0.6.2](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/token/ERC721/extensions/IERC721Metadata.sol#L4)


### 41. solc-version

**Severity:** Informational  
**Confidence:** High

#### Description

Version constraint \>=0.8.4 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - FullInlinerNonExpressionSplitArgumentEvaluationOrder - MissingSideEffectsOnSelectorAccess - AbiReencodingHeadOverflowWithStaticArrayCleanup - DirtyBytesArrayToStorage - DataLocationChangeInInternalOverride - NestedCalldataArrayAbiReencodingSizeValidation - SignedImmutables. It is used by: - \>=0.8.4 (lib/openzeppelin-contracts/contracts/access/IAccessControl.sol\#4) - \>=0.8.4 (lib/openzeppelin-contracts/contracts/interfaces/draft-IERC6093.sol\#4)

#### Affected Elements

- **\>=0.8.4** (lib/openzeppelin-contracts/contracts/access/IAccessControl.sol:4) \[Dependencia\]

- **\>=0.8.4** (lib/openzeppelin-contracts/contracts/interfaces/draft-IERC6093.sol:4) \[Dependencia\]

#### Slither Details

Version constraint \>=0.8.4 contains known severe issues ([https://solidity.readthedocs.io/en/latest/bugs.html](https://solidity.readthedocs.io/en/latest/bugs.html)) - FullInlinerNonExpressionSplitArgumentEvaluationOrder - MissingSideEffectsOnSelectorAccess - AbiReencodingHeadOverflowWithStaticArrayCleanup - DirtyBytesArrayToStorage - DataLocationChangeInInternalOverride - NestedCalldataArrayAbiReencodingSizeValidation - SignedImmutables. It is used by: - [\>=0.8.4](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/access/IAccessControl.sol#L4) - [\>=0.8.4](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/interfaces/draft-IERC6093.sol#L4)


### 42. too-many-digits

**Severity:** Informational  
**Confidence:** Medium

#### Description

Math.log2(uint256) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#619-658) uses literals with too many digits: - r = r | byte(uint256,uint256)(x \>\> r,0x0000010102020202030303030303030300000000000000000000000000000000) (lib/openzeppelin-contracts/contracts/utils/math/Math.sol\#656)

#### Affected Elements

- **log2** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:619) \[Dependencia\]

- **r = r | byte(uint256,uint256)(x \>\> r,0x0000010102020202030303030303030300000000000000000000000000000000)** (lib/openzeppelin-contracts/contracts/utils/math/Math.sol:656) \[Dependencia\]

#### Slither Details

[Math.log2(uint256)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L619-L658) uses literals with too many digits: - [r = r | byte(uint256,uint256)(x \>\> r,0x0000010102020202030303030303030300000000000000000000000000000000)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/math/Math.sol#L656)


### 43. too-many-digits

**Severity:** Informational  
**Confidence:** Medium

#### Description

Bytes.reverseBytes32(bytes32) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#258-272) uses literals with too many digits: - value = ((value \>\> 32) & 0x00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF) | ((value & 0x00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF) \<\< 32) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#265-267)

#### Affected Elements

- **reverseBytes32** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:258) \[Dependencia\]

- **value = ((value \>\> 32) & 0x00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF) | ((value & 0x00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF) \<\< 32)** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:265) \[Dependencia\]

#### Slither Details

[Bytes.reverseBytes32(bytes32)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L258-L272) uses literals with too many digits: - [value = ((value \>\> 32) & 0x00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF) | ((value & 0x00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF) \<\< 32)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L265-L267)


### 44. too-many-digits

**Severity:** Informational  
**Confidence:** Medium

#### Description

Bytes.toNibbles(bytes) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#210-245) uses literals with too many digits: - chunk\_toNibbles\_asm\_0 = 0x0000000000000000ffffffffffffffff0000000000000000ffffffffffffffff & chunk\_toNibbles\_asm\_0 \<\< 64 | chunk\_toNibbles\_asm\_0 (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#222-225)

#### Affected Elements

- **toNibbles** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:210) \[Dependencia\]

- **chunk\_toNibbles\_asm\_0 = 0x0000000000000000ffffffffffffffff0000000000000000ffffffffffffffff & chunk\_toNibbles\_asm\_0 \<\< 64 | chunk\_toNibbles\_asm\_0** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:222) \[Dependencia\]

#### Slither Details

[Bytes.toNibbles(bytes)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L210-L245) uses literals with too many digits: - [chunk\_toNibbles\_asm\_0 = 0x0000000000000000ffffffffffffffff0000000000000000ffffffffffffffff & chunk\_toNibbles\_asm\_0 \<\< 64 | chunk\_toNibbles\_asm\_0](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L222-L225)


### 45. too-many-digits

**Severity:** Informational  
**Confidence:** Medium

#### Description

Bytes.reverseBytes16(bytes16) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#275-283) uses literals with too many digits: - value = ((value & 0xFFFFFFFF00000000FFFFFFFF00000000) \>\> 32) | ((value & 0x00000000FFFFFFFF00000000FFFFFFFF) \<\< 32) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#280-281)

#### Affected Elements

- **reverseBytes16** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:275) \[Dependencia\]

- **value = ((value & 0xFFFFFFFF00000000FFFFFFFF00000000) \>\> 32) | ((value & 0x00000000FFFFFFFF00000000FFFFFFFF) \<\< 32)** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:280) \[Dependencia\]

#### Slither Details

[Bytes.reverseBytes16(bytes16)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L275-L283) uses literals with too many digits: - [value = ((value & 0xFFFFFFFF00000000FFFFFFFF00000000) \>\> 32) | ((value & 0x00000000FFFFFFFF00000000FFFFFFFF) \<\< 32)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L280-L281)


### 46. too-many-digits

**Severity:** Informational  
**Confidence:** Medium

#### Description

Bytes.toNibbles(bytes) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#210-245) uses literals with too many digits: - chunk\_toNibbles\_asm\_0 = 0x00000000ffffffff00000000ffffffff00000000ffffffff00000000ffffffff & chunk\_toNibbles\_asm\_0 \<\< 32 | chunk\_toNibbles\_asm\_0 (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#226-229)

#### Affected Elements

- **toNibbles** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:210) \[Dependencia\]

- **chunk\_toNibbles\_asm\_0 = 0x00000000ffffffff00000000ffffffff00000000ffffffff00000000ffffffff & chunk\_toNibbles\_asm\_0 \<\< 32 | chunk\_toNibbles\_asm\_0** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:226) \[Dependencia\]

#### Slither Details

[Bytes.toNibbles(bytes)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L210-L245) uses literals with too many digits: - [chunk\_toNibbles\_asm\_0 = 0x00000000ffffffff00000000ffffffff00000000ffffffff00000000ffffffff & chunk\_toNibbles\_asm\_0 \<\< 32 | chunk\_toNibbles\_asm\_0](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L226-L229)


### 47. too-many-digits

**Severity:** Informational  
**Confidence:** Medium

#### Description

Bytes.reverseBytes32(bytes32) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#258-272) uses literals with too many digits: - value = ((value \>\> 64) & 0x0000000000000000FFFFFFFFFFFFFFFF0000000000000000FFFFFFFFFFFFFFFF) | ((value & 0x0000000000000000FFFFFFFFFFFFFFFF0000000000000000FFFFFFFFFFFFFFFF) \<\< 64) (lib/openzeppelin-contracts/contracts/utils/Bytes.sol\#268-270)

#### Affected Elements

- **reverseBytes32** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:258) \[Dependencia\]

- **value = ((value \>\> 64) & 0x0000000000000000FFFFFFFFFFFFFFFF0000000000000000FFFFFFFFFFFFFFFF) | ((value & 0x0000000000000000FFFFFFFFFFFFFFFF0000000000000000FFFFFFFFFFFFFFFF) \<\< 64)** (lib/openzeppelin-contracts/contracts/utils/Bytes.sol:268) \[Dependencia\]

#### Slither Details

[Bytes.reverseBytes32(bytes32)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L258-L272) uses literals with too many digits: - [value = ((value \>\> 64) & 0x0000000000000000FFFFFFFFFFFFFFFF0000000000000000FFFFFFFFFFFFFFFF) | ((value & 0x0000000000000000FFFFFFFFFFFFFFFF0000000000000000FFFFFFFFFFFFFFFF) \<\< 64)](file:///home/roberto/Documentos/desarrollo-smart-contracts-y-dapps/diplo-blockchain-tf/contract/lib/openzeppelin-contracts/contracts/utils/Bytes.sol#L268-L270)


